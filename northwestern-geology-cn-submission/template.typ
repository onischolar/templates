#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let z=10.5pt
 let g=4.5pt
 let font=(..latin-serif,..zh-serif)
 let gtext(t,s,f,weight:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:weight,t)
 let lab(t)=text(font:zh-sans,weight:"bold",t)
 let lline(t,s,ff,above:0pt,below:0pt,weight:"regular")=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  align(center,gtext(t,s,ff,weight:weight))
 })
 let exact(a)=a.affiliation_list.map(x=>x.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let us=raw.map(x=>x.name).filter(p).dedup()
 let n(u)=str(us.position(x=>x==u)+1)
 let tr(u)={
  let q=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if q!=none{q.name_en}
 }
 let authors(en:false)={
  let xx=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let used=xx.map(exact).flatten().dedup()
  let shown=if en{us.filter(u=>u in used and p(tr(u)))}else{us}
  let face=if en{latin-serif}else{zh-kai}
  if xx.len()>0{
   let names=xx.map(x=>{
    let nums=exact(x).filter(u=>u in shown)
    let indices=nums.map(n)
    let mark=(indices+if x.name==f("corresponding"){("*",)}else{()}).join(",")
    [#if en{x.name_en}else{x.name}#if p(mark){super(mark)}]
   }).join(if en{", "}else{"，"})
   lline(names,14pt,face,above:3pt,below:7pt)
  }
  if shown.len()>0{
   let group=shown.map(u=>[#n(u). #if en{tr(u)}else{u}]).join(if en{[; ]}else{[；]})
   lline([( #group )],9pt,if en{latin-serif}else{font},below:9pt)
  }
 }
 let ecaps=(:)
 if p(f("captions_en")){
  for ln in f("captions_en").split("\n"){
   let q=ln.split("=")
   if q.len()>1 and p(q.first()){ecaps.insert(q.first(),q.slice(1).join("="))}
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(left:73.7pt,right:51.05pt,top:99.25pt,bottom:38.8pt),header:none,footer:none,numbering:none)
 set text(font:font,size:z,top-edge:z,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:g,spacing:g,justify:true)
 let hs=(counter("epc-h1"),counter("epc-h2"),counter("epc-h3"),counter("epc-h4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  context{
   let intro=i==0 and hs.first().get().at(0,default:0)==0 and [引言]==x.body
   if not intro{hs.at(i).step()}
   for c in hs.slice(i+1){c.update(0)}
   context{
    let n=hs.slice(0,i+1).map(c=>str(c.get().at(0,default:0))).join(".")
    block(sticky:true,above:if i==0{8pt}else{6pt},below:6pt,{
     set par(first-line-indent:0pt,justify:false)
     gtext([#if not intro{n;h(.8em)}#x.body],if intro{16pt}else{14pt},if i < 2{zh-sans}else{font},weight:if i < 2{"bold"}else{"regular"})
    })
   }
  }
 }
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.4pt),clearance:6pt,gap:4.5pt)
 show footnote.entry:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f => {
   if f.caption != none { block(width:100%,sticky:true,below:f.gap,align(center,f.caption)) }
   set align(center)
   show block:set block(breakable:true)
   f.body
 }
 show figure.caption:x=>context {
  let idx=x.counter.get().at(0,default:1)
  let tab=x.kind==table
  let vid=str(idx)
  let k=(if tab{"表"}else{"图"})+vid
  let t=ecaps.at(k,default:none)
  block(width:100%,sticky:tab,above:5pt,below:5pt,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   align(center,{
    gtext([#k#h(.65em)#x.body],10pt,zh-sans,weight:"bold")
    if p(t){linebreak();gtext([#if tab{[Table]}else{[Fig.]}#h(.4em)#vid#h(.65em)#t],9pt,latin-serif)}
   })
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.42pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 let field(label,arg,en:false,kai:false,inset:0pt)=if p(arg){
  set text(font:if en{latin-serif}else if kai{zh-kai}else{font},size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:true)
  block(width:100%,pad(x:inset,par([#if en{strong(label)}else if kai{strong(label)}else{lab(label)}#arg])))
 }
 v(28.5pt)
 lline(meta.title,22pt,zh-sans,below:15pt,weight:"bold")
 authors()
 if p(s("abstract")){field([摘  要　],s("abstract"),inset:21.3pt)}
 if meta.keywords_list.len()>0{field([关键词　],meta.keywords_list.join("；"),kai:true,inset:21.3pt)}
 let labels=((([中图分类号：]),f("clc")),(([文献标志码：]),f("document_type")),(([文章编号：]),f("article_number")))
 let codes=labels.filter(x=>p(x.last())).map(x=>[#x.first()#x.last()])
 if codes.len()>0{field([],codes.join(h(1em)),kai:true,inset:21.3pt)}
 if not meta.is_blind{
  let values=((([收稿日期：]),f("received")),(([基金项目：]),f("funding")),(([作者简介：]),f("first_bio")),(([通信作者：]),f("corresponding_bio")))
  let notes=values.filter(q=>p(q.last())).map(q=>[#lab(q.first())#q.last()])
  if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()));counter(footnote).update(0)}
 }
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(11pt)
  if p(f("title_en")){lline(f("title_en"),14pt,latin-serif,below:9pt,weight:"bold")}
  authors(en:true)
  if p(s("abstract-en")){field([Abstract: ],s("abstract-en"),en:true)}
  if meta.keywords_en_list.len()>0{field([Keywords: ],meta.keywords_en_list.join("; "),en:true)}
 }
 v(9pt)
 s("body")
 if p(s("appendix")){block(sticky:true,gtext([附录],14pt,zh-sans,weight:"bold"));s("appendix")}
 if not meta.is_blind and p(s("acknowledgements")){
  block(above:9pt,{set text(font:zh-kai);[致谢：#s("acknowledgements")]})
 }
 if slots.bibliography not in (none,[]){
  block(sticky:true,above:8pt,below:6pt,gtext([参考文献（References）：],14pt,zh-sans,weight:"bold"))
  set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
  let refs=(:)
  if p(f("translated_refs")){
   for ln in f("translated_refs").split("\n"){
    let x=ln.split("=")
    if x.len()>1 and p(x.first()){refs.insert(x.first(),x.slice(1).join("="))}
   }
  }
  (slots.at("bib_manual", default: none))
  for e in slots.bib_entries{
   let tr=if e.lang=="zh" and e.key!=""{refs.at(e.key,default:none)}
   block(width:100%,below:g,{
    if e.target!=none{[#metadata(none)#label(e.target)]}
    par({
     e.body
     if p(tr){linebreak();gtext(tr,10.5pt,latin-serif)}
    })
   })
  }
 }
 if not meta.is_blind and p(f("contact")){block(above:12pt,gtext(f("contact"),10.5pt,font))}
}
