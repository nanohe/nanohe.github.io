/**
 * Hexo comments injector - injects lowdb comment UI on post pages
 * Configure in _config.yml:
 *   comments_lowdb:
 *     enable: true
 *     api_url: "http://localhost:4001"
 */

hexo.extend.injector.register(
  'body_end',
  function () {
    const cfg = (hexo.theme && hexo.theme.config && hexo.theme.config.comments_lowdb) || (hexo.config && hexo.config.comments_lowdb) || {};
    if (!cfg.enable || !cfg.api_url) return '';
    const apiUrl = cfg.api_url.replace(/\/$/, '');
    return `
<div id="lowdb-comments-wrapper" class="outer lowdb-comments-wrapper" style="max-width:900px;margin:1em auto;padding:0 2em;">
<section id="comments" class="lowdb-comments" style="margin-top:2em;padding:1.5em;background:#fff;border-radius:6px;box-shadow:1px 2px 3px #ddd;border:1px solid #ddd;">
  <h3 style="margin-top:0;">Comments</h3>
  <div id="comments-list"></div>
  <form id="comment-form" style="margin-top:1.5em;">
    <p>
      <input type="text" name="author" placeholder="Name *" required style="width:100%;max-width:300px;padding:8px;margin:4px 0;" />
    </p>
    <p>
      <input type="email" name="email" placeholder="Email (optional)" style="width:100%;max-width:300px;padding:8px;margin:4px 0;" />
    </p>
    <p>
      <textarea name="content" placeholder="Your comment *" required rows="4" style="width:100%;max-width:500px;padding:8px;margin:4px 0;resize:vertical;"></textarea>
    </p>
    <p>
      <button type="submit" style="padding:8px 16px;background:#555;color:#fff;border:none;border-radius:4px;cursor:pointer;">Submit</button>
    </p>
  </form>
</section>
<script>
(function(){
  var apiUrl=window.location.protocol+'//'+window.location.hostname+':4001';
  var articleId=window.location.pathname.replace(/^\\//,'').replace(/\\/?$/,'/');
  if(!articleId) articleId='/';
  var listEl=document.getElementById('comments-list');
  var formEl=document.getElementById('comment-form');
  function render(comments){
    if(!comments.length){ listEl.innerHTML='<p style="color:#999;">No comments yet. Be the first!</p>'; return; }
    listEl.innerHTML=comments.map(function(c){
      var d=new Date(c.createdAt);
      var dateStr=d.toLocaleDateString()+' '+d.toLocaleTimeString([],{hour:'2-digit',minute:'2-digit'});
      return '<div class="comment-item" style="padding:12px 0;border-bottom:1px solid #eee;margin-bottom:8px;"><div style="font-weight:600;color:#333;">'+escapeHtml(c.author)+'</div><div style="font-size:0.9em;color:#999;">'+dateStr+'</div><div style="margin-top:6px;">'+escapeHtml(c.content).replace(/\\n/g,'<br>')+'</div></div>';
    }).join('');
  }
  function escapeHtml(s){ var d=document.createElement('div'); d.textContent=s; return d.innerHTML; }
  function load(){
    fetch(apiUrl+'/api/comments/'+encodeURIComponent(articleId)).then(function(r){return r.json();}).then(render).catch(function(){ listEl.innerHTML='<p style="color:#c00;">Could not load comments.</p>'; });
  }
  formEl&&formEl.addEventListener('submit',function(e){
    e.preventDefault();
    var fd=new FormData(formEl);
    var data={articleId:articleId,author:fd.get('author')||'',content:fd.get('content')||'',email:fd.get('email')||''};
    fetch(apiUrl+'/api/comments',{method:'POST',headers:{'Content-Type':'application/json'},body:JSON.stringify(data)}).then(function(r){return r.json();}).then(function(){
      formEl.reset();
      load();
    }).catch(function(){ alert('Failed to post comment.'); });
  });
  load();
})();
</script>
<script>
(function(){
  var wrap=document.getElementById('lowdb-comments-wrapper');
  var main=document.getElementById('main');
  if(wrap&&main){ main.appendChild(wrap); }
  var footer=document.querySelector('.article-footer');
  if(footer){
    var a=document.createElement('a');
    a.href='#comments';
    a.className='article-comment-link';
    a.innerHTML='<span class="fa fa-comment"></span> Comment';
    footer.insertBefore(a,footer.firstChild);
  }
})();
</script>
</div>
`;
  },
  'post'
);
