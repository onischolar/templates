#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

 show:oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let p(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let ls=latin-serif.slice(0,5)
 let font=(..ls,..zh-serif)
 let z=10pt
 let tf(x,n,ff:font,w:"regular")=text(x,font:ff,size:n,top-edge:n,bottom-edge:0pt,weight:w)
 let fixed(x,n,ff:font,w:"regular",b:0pt,a:0pt,g:8.75pt,sticky:false,just:false)=block(width:100%,below:b,above:a,sticky:sticky,{
  set par(first-line-indent:0pt,justify:just,leading:g,spacing:g)
  tf(x,n,ff:ff,w:w)
 })
 let maps(k)={
  let o=(:)
  if p(f(k)){for v in f(k).split("\n"){let q=v.split("=");if q.len()>1 and p(q.first()){o.insert(q.first(),q.slice(1).join("="))}}}
  o
 }
 let zh-bio=maps("bio_zh")
 let en-bio=maps("bio_en")
 let corr=if p(f("corresponding")){f("corresponding").split("\n")}else{()}
 let english(a)=a.at("name_en",default:none)
 let aff(a)=a.affiliation_list.map(u=>u.name).filter(p).dedup()
 let unit=a.map(aff).flatten().dedup()
 let id(u)=str(unit.position(x=>x==u)+1)
 let used=en=>a.filter(x=>not en or p(english(x)))
 let authors(en:false)=used(en).map(x=>{
  let sup=if unit.len()>1{aff(x).map(id).join(",")}else{""}
  let picks=if x.name in corr{sup+"*"}else{sup}
  [#if en{english(x)}else{x.name}#if p(picks){super(picks)}]
 }).join(if en{", "}else{"，"})
 let named-unit=maps("corresponding_email")
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:595.35pt,height:793.8pt,margin:(left:53.85pt,right:53.85pt,top:85.05pt,bottom:51.05pt),header:none,footer-descent:0pt,footer:context place(top+center,dy:-7.05pt,tf(counter(page).display("1"),9pt,ff:ls)),numbering:none)
 set text(font:font,size:z,lang:"zh",top-edge:z,bottom-edge:0pt)
 set par(first-line-indent:(amount:20.8pt,all:true),leading:8.75pt,spacing:8.75pt,justify:true)
 set footnote.entry(separator:[],clearance:0pt,gap:0pt,indent:0pt)
 show footnote.entry:_=>[]
 let hc=(counter("wa-h1"),counter("wa-h2"),counter("wa-h3"),counter("wa-h4"))
 show heading:x=>context{
  let i=calc.min(4,x.level)-1
  let intro=i==0 and x.body==[引言] and hc.first().get().first()==0
  if not intro{hc.at(i).step()}
  for q in hc.slice(i+1){q.update(0)}
  context{
   let tag=if intro{"0"}else{hc.slice(0,i+1).map(q=>str(q.get().first())).join(".")}
   fixed([#tag#h(.77em)#x.body],if i==0{12pt}else{10.5pt},ff:zh-serif,w:"bold",a:if i==0{8pt}else{10pt},b:4pt,sticky:true)
  }
 }
 set math.equation(numbering:"(1)",number-align:end+horizon)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:x=>context{
  block(width:100%,above:7.5pt,below:6pt,sticky:x.kind==table,{set par(first-line-indent:0pt,justify:false,leading:5.7pt,spacing:5.7pt);align(center,tf([#x.supplement#x.counter.display(x.numbering)#h(.7em)#x.body],8pt))})
 }
 set table(stroke:none,align:left,inset:(x:4pt,y:4.1pt))
 show table.cell:set text(font:font,size:8pt,top-edge:8pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:5.7pt,spacing:5.7pt)
 show table:x=>{
  let hd=x.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not x.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:x.columns,align:x.align,inset:x.inset,table.header(table.hline(stroke:.7pt),..hd.children,table.hline(stroke:.4pt)),..x.children.slice(1),table.hline(stroke:.7pt))
  }else{x}
 }
 v(33.45pt)
 fixed(meta.title,20pt,ff:zh-serif,w:"bold",sticky:true,b:if p(f("title_en")){8.7pt}else{12pt})
 if p(f("title_en")){fixed(f("title_en"),20pt,ff:ls,sticky:true,b:if a.len()>0{21.5pt}else{16pt})}
 if a.len()>0{
  fixed(authors(),12pt,ff:zh-kai,sticky:true,b:if used(true).len()>0{11.3pt}else{8.3pt})
  if used(true).len()>0{fixed(authors(en:true),12pt,ff:ls,sticky:true,b:13.3pt)}
  for u in unit{fixed([#id(u).#h(.13em)#u],8pt,b:6.95pt)}
  let mails=used(false).filter(x=>x.name in corr).map(x=>named-unit.at(x.name,default:none)).filter(p)
  if mails.len()>0{fixed([#text("*") 通信作者，邮箱：#mails.dedup().join("；")],8pt,b:6.95pt)}
  let received=((f("received"),[收稿]),(f("revised"),[修回]),(f("accepted"),[录用])).filter(t=>p(t.first()))
  if received.len()>0{fixed(received.map(t=>[#t.first()#t.last()]).join("，"),8pt,a:8.3pt,b:6.9pt)}
  if p(f("funding")){fixed(f("funding"),8pt,b:8.25pt)}
 }
 let emit(label,val,en:false,a:0pt)=if p(val){fixed([#strong(label)#val],10pt,ff:if en{ls}else{font},a:a,g:if en{3.7pt}else{8.4pt},just:true)}
 emit([摘要：],s("abstract"),a:if a.len()>0{29.6pt}else{23pt})
 emit([Abstract: ],s("abstract-en"),en:true,a:13.6pt)
 if meta.keywords_list.len()>0{emit([关键词：],meta.keywords_list.join("，"),a:13.6pt)}
 if meta.keywords_en_list.len()>0{emit([Keywords: ],meta.keywords_en_list.join(", "),en:true,a:13.6pt)}
 v(30pt)
 let notes-n=counter("wa-endnotes")
 {
  show footnote:x=>{
   notes-n.step()
   context{
    let k=notes-n.get().first()
    [#metadata((k,x.body)) <wa-endnote>#link(label("wa-note-"+str(k)),super(str(k)+"）"))]
   }
  }
  s("body")
  if p(s("appendix")){fixed([附录],10.5pt,ff:zh-serif,w:"bold",a:8pt,sticky:true);s("appendix")}
 }
 if not meta.is_blind and p(s("acknowledgements")){
  fixed([致谢],10.5pt,ff:zh-serif,w:"bold",a:8pt,sticky:true)
  s("acknowledgements")
 }
 context {
  let notes=query(<wa-endnote>)
  if notes.len()>0{
   fixed([注释],10.5pt,ff:zh-serif,w:"bold",a:24pt,b:8pt,sticky:true)
   set text(font:font,size:8pt,top-edge:8pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,justify:true,leading:5.7pt,spacing:5.7pt)
   for q in notes{
    let (k,body)=q.value
    [#metadata(none)#label("wa-note-"+str(k))]
    par([#k）#body])
   }
  }
 }
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  fixed([参考文献],10.5pt,ff:zh-serif,w:"bold",a:24pt,b:8pt,sticky:true)
  set text(font:font,size:8pt,top-edge:8pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:5.7pt,spacing:5.7pt)
    slots.at("bib_manual",default:none)
  for e in slots.bib_entries{
   if e.target!=none{[#metadata(none)#label(e.target)]}
   pad(left:13pt,par({h(-13pt);if e.label!=none{e.label};e.body}))
  }
 }
 for (label,val) in (([伦理声明],if not meta.is_blind{f("ethics")}),([AIGC 使用声明],f("aigc_disclosure"))){
  if p(val){fixed(label,10.5pt,ff:zh-serif,w:"bold",a:24pt,b:8pt,sticky:true);fixed(val,10pt,g:8.75pt,just:true)}
 }
 if not meta.is_blind and a.any(x=>p(zh-bio.at(x.name,default:none)) or p(en-bio.at(x.name,default:none))){
  pagebreak(weak:true)
  fixed([附：作者信息],10pt,ff:zh-serif,w:"bold",b:23pt,sticky:true)
  for x in a{
   let bz=zh-bio.at(x.name,default:none)
   let be=en-bio.at(x.name,default:none)
   let mail=named-unit.at(x.name,default:none)
   let is-c=x.name in corr
   fixed([#x.name#if is-c{[#text("*")（通信作者）]}],10pt,sticky:true)
   if p(bz){fixed(bz,10pt)}
   if p(english(x)){fixed([#english(x)#if is-c{[#text("*") (Corresponding Author)]}],10pt,ff:ls,sticky:true)}
   if p(be){fixed(be,10pt,ff:ls)}
   if is-c and p(mail){fixed(mail,10pt,ff:ls)}
   v(16pt)
  }
 }
}
