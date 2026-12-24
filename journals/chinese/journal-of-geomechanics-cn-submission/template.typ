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
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let l=latin-serif.slice(0,5)
 let serif=(..l,..zh-serif)
 let sans=(..l,..zh-sans)
 let fsong=(..l,..zh-fangsong)
 let kai=(..l,..zh-kai)
 let face(x,z,font:serif,w:"regular")=text(x,font:font,size:z,weight:w,top-edge:z,bottom-edge:0pt)
 let lineblock(x,z,font:serif,w:"regular",g:5.5pt,above:0pt,below:0pt,justify:false)=block(width:100%,above:above,below:below,{
  set par(first-line-indent:0pt,justify:justify,leading:g,spacing:g)
  face(x,z,font:font,w:w)
 })
 let data(k)={
  let out=(:)
  if p(f(k)){for ln in f(k).split("\n"){let q=ln.split("=");if q.len()>1 and p(q.first()){out.insert(q.first(),q.slice(1).join("="))}}}
  out
 }
 let captions-en=data("captions_en")
 let translations=data("reference_en")
 let names(u)=u.affiliation_list.map(i=>i.name).filter(p).dedup()
 let raw=a.map(u=>u.affiliation_list).flatten()
 let units=raw.map(i=>i.name).filter(p).dedup()
 let trans(unit)={
  let q=raw.find(i=>i.name==unit and p(i.at("name_en",default:none)))
  if q!=none{q.name_en}
 }
 let n(unit)=str(units.position(u=>u==unit)+1)
 let en-authors=a.filter(u=>p(u.at("name_en",default:none)))
 let en-units=units.filter(unit=>unit in en-authors.map(names).flatten() and p(trans(unit)))
 let names-line(auth,en:false)=auth.map(u=>{
  let ls=names(u).filter(i=>not en or i in en-units)
  let z=if en{u.name_en}else if u.name.matches(regex("^\\p{script=Han}{2}$")).len()==1{u.name.clusters().join(" ")}else{u.name}
  [#z#if ls.len()>0{super(ls.map(n).join(","))}]
 }).join(if en{", "}else{"，"})
 set document(title:meta.title,author:a.map(u=>u.name))
 set page(paper:"a4",margin:(x:16mm,top:34mm,bottom:20mm),numbering:none,header:none,footer:none)
 set text(font:serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.5pt,spacing:5.5pt)
 let hc=(counter("jog1"),counter("jog2"),counter("jog3"),counter("jog4"))
 show heading:x=>{
  let i=calc.min(x.level,4)-1
  if not (i==0 and x.body==[引言]){
   hc.at(i).step()
   for c in hc.slice(i+1){c.update(0)}
   context{
    let ix=hc.slice(0,i+1).map(c=>str(c.get().first())).join(".")
    lineblock([#ix#h(2em)#x.body],if i==0{14pt}else{10.5pt},font:(fsong,sans,kai,serif).at(i),w:if i==1{"bold"}else{"regular"},above:if i==0{16pt}else{4.5pt},below:if i==0{16pt}else{3pt})
   }
  }
 }
 set math.equation(numbering:"(1)",number-align:end+horizon)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:25%,stroke:.4pt),clearance:6pt,gap:5.5pt)
 show footnote.entry:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:x=>context{
  let tab=x.kind==table
  let idx=x.counter.get().first()
  let mark=(if tab{"表"}else{"图"})+str(idx)
  let en=captions-en.at(mark,default:none)
  block(sticky:tab,above:5.5pt,below:5.5pt,width:100%,{
   set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
   face([#x.supplement #idx#h(.5em)#x.body],if tab{9pt}else{10.5pt},font:if tab{sans}else{fsong},w:if tab{"bold"}else{"regular"})
   if p(en){linebreak();face([#if tab{[Table]}else{[Fig.]} #idx#h(.5em)#en],9pt,font:l)}
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:2pt))
 show table.cell:set text(font:serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..hd.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.8pt))
  }else{t}
 }
 let value(lbl,val,font:serif,lfont:sans,above:0pt)=if p(val){
  lineblock([#text(lbl,font:lfont,weight:"bold")#val],10.5pt,font:font,above:above,justify:true)
 }
 if not meta.is_blind{
  if p(f("citation_zh")){lineblock([引用格式：#(f("citation_zh"))],7.5pt,font:sans,g:1.5pt)}
  if p(f("citation_en")){lineblock([Citation: #(f("citation_en"))],7.5pt,font:l,g:1.5pt)}
 }
 let cit=not meta.is_blind and (p(f("citation_zh")) or p(f("citation_en")))
 if not cit{v(19.5pt)}
 lineblock(meta.title,18pt,font:sans,w:"bold",g:5.5pt,above:if cit{5pt}else{0pt},below:if cit{28.5pt}else{16pt})
 if a.len()>0{lineblock(names-line(a),14pt,font:fsong,g:5.5pt,below:12pt)}
 if en-authors.len()>0{lineblock(names-line(en-authors,en:true),10.5pt,font:l,below:10pt)}
 for u in units{lineblock([#n(u). #u],9pt,g:7pt)}
 if en-units.len()>0{v(7pt)}
 for u in en-units{lineblock([#n(u). #{show regex("\\b[0-9]{5,6}\\b"):t=>text(style:"normal",t);emph(trans(u))}],9pt,font:l,g:7pt)}
 if p(f("title_en")){lineblock(f("title_en"),10.5pt,font:l,w:"bold",above:10pt,below:5.5pt)}
 value([Abstract: ],s("abstract-en"),font:l,lfont:l,above:8pt)
 if meta.keywords_en_list.len()>0{value([Keywords: ],meta.keywords_en_list.join("; "),font:l,lfont:l)}
 value([摘要：],s("abstract"),font:fsong,above:8pt)
 if meta.keywords_list.len()>0{value([关键词：],meta.keywords_list.join("；"),font:fsong)}
 let ids=((([中图分类号：]),f("clc")),(([文献标识码：]),f("doc_mark")),(([文章编号：]),if not meta.is_blind{f("article_number")})).filter(q=>p(q.last()))
 if ids.len()>0{lineblock(ids.map(q=>[#text(q.first(),font:sans,weight:"bold")#q.last()]).join(h(2em)),10.5pt)}
 if not meta.is_blind{
  let dd=((([收稿日期：]),f("received")),(([修回日期：]),f("revised")),(([责任编辑：]),f("editor"))).filter(q=>p(q.last()))
  let notes=((([基金项目：]),f("funding")),(([]),f("funding_en")),(([第一作者：]),f("first_author")),(([通讯作者：]),f("correspondence")))
  let xx=notes.filter(q=>p(q.last())).map(q=>[#text(q.first(),font:sans)#q.last()])
  if dd.len()>0{xx.insert(0,dd.map(q=>[#text(q.first(),font:sans)#q.last()]).join("；"))}
  if xx.len()>0{footnote(numbering:_=>[],xx.join(linebreak()));counter(footnote).update(0)}
 }
 v(12pt)
 s("body")
 if not meta.is_blind and p(s("acknowledgements")){
  lineblock([#text([致谢：],font:sans,weight:"bold")#s("acknowledgements")],10.5pt,font:kai,above:8pt)
 }
 if p(s("appendix")){lineblock([附录],10.5pt,font:sans,w:"bold",above:10pt);s("appendix")}
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  let beng=(..l,..zh-serif)
  let zh=slots.bib_entries.filter(e=>e.lang=="zh").sorted(key:e=>e.at("order",default:e.index))
  let entry(en:false,x)={
   let tr=if en and x.lang=="zh"{translations.at(x.key,default:none)}
   block(width:100%,above:0pt,below:8.5pt,{
    if en and x.target!=none{[#metadata(none)#label(x.target)]}
    pad(left:15pt,par(h(-15pt)+face(if p(tr){tr}else{x.body},7.5pt,font:if en{beng}else{serif})))
   })
  }
  set par(first-line-indent:0pt,leading:8.5pt,spacing:8.5pt,justify:false)
  lineblock([参考文献],10.5pt,font:sans,w:"bold",above:8pt,below:5pt)
    (slots.at("bib_manual", default: none))
  for e in slots.bib_entries{entry(en:true,e)}
  if zh.len()>0{
   let safe=calc.min(2,zh.len())
   block(breakable:false,{
    lineblock([附中文参考文献],10.5pt,font:sans,w:"bold",above:8pt,below:5pt)
    for e in zh.slice(0,safe){entry(e)}
   })
   for e in zh.slice(safe){entry(e)}
  }
 }
}
