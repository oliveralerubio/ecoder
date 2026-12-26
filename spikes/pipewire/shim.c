#include <pipewire/pipewire.h>
#include <spa/param/audio/format-utils.h>
struct st { struct pw_main_loop *l; struct pw_stream *s; float *out; size_t cap, n; };
static void proc(void *d){ struct st *x=d; struct pw_buffer *b=pw_stream_dequeue_buffer(x->s); if(!b) return;
  struct spa_data *a=&b->buffer->datas[0]; if(a->data){ size_t k=a->chunk->size/4; float *f=a->data; while(k-- && x->n<x->cap) x->out[x->n++]=*f++; }
  pw_stream_queue_buffer(x->s,b); if(x->n>=x->cap) pw_main_loop_quit(x->l); }
static const struct pw_stream_events ev={PW_VERSION_STREAM_EVENTS,.process=proc};
static void stop(void *d,uint64_t e){ pw_main_loop_quit(((struct st*)d)->l); }
long oido_record(float *out,size_t cap,int sink){ pw_init(NULL,NULL); struct st x={.out=out,.cap=cap}; x.l=pw_main_loop_new(NULL);
  struct pw_properties *p=pw_properties_new(PW_KEY_MEDIA_TYPE,"Audio",PW_KEY_MEDIA_CATEGORY,"Capture",NULL); if(sink) pw_properties_set(p,PW_KEY_STREAM_CAPTURE_SINK,"true");
  x.s=pw_stream_new_simple(pw_main_loop_get_loop(x.l),"oido-spike",p,&ev,&x); uint8_t buf[1024]; struct spa_pod_builder b=SPA_POD_BUILDER_INIT(buf,sizeof buf);
  const struct spa_pod *pr[1]={spa_format_audio_raw_build(&b,SPA_PARAM_EnumFormat,&SPA_AUDIO_INFO_RAW_INIT(.format=SPA_AUDIO_FORMAT_F32,.channels=1,.rate=16000))};
  pw_stream_connect(x.s,PW_DIRECTION_INPUT,PW_ID_ANY,PW_STREAM_FLAG_AUTOCONNECT|PW_STREAM_FLAG_MAP_BUFFERS,pr,1);
  struct spa_source *t=pw_loop_add_timer(pw_main_loop_get_loop(x.l),stop,&x); struct timespec v={4,0}; pw_loop_update_timer(pw_main_loop_get_loop(x.l),t,&v,NULL,false);
  pw_main_loop_run(x.l); pw_stream_destroy(x.s); pw_main_loop_destroy(x.l); return (long)x.n; }
