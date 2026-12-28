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

  show figure.where(kind:image,placement:none):set block(above:15.6pt,below:15.6pt)
  show figure.where(kind:image):it=>context{
    if it.placement!=none{set place(clearance:calc.max((15.6pt).to-absolute(),place.clearance.to-absolute()));it}else{it}
  }
 show: oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let p(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let raw=authors.map(a=>a.affiliation_list).flatten()
 let own(a)=a.affiliation_list.map(z=>z.name).filter(p).dedup()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(v=>v==u)+1)
 let tr(u)={
  let e=raw.find(v=>v.name==u and p(v.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let cz(t,sz,face,bold:false,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,justify:false,leading:5.1pt,spacing:5.1pt)
  align(center,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},t))
 })
 let names(en:false)={
  let a=if en{authors.filter(x=>p(x.at("name_en",default:none)))}else{authors}
  let active=a.map(own).flatten().dedup()
  let uu=units.filter(u=>u in active and (not en or p(tr(u))))
  if a.len()>0{
   let an=a.map(x=> {
    let ns=own(x).filter(u=>u in uu)
    [#if en{x.name_en}else{x.name}#if units.len()>1 and ns.len()>0{super(ns.map(n).join(","))}]
   }).join(if en{", "}else{"，"})
   cz(an,12pt,if en{latin-serif}else{zh-serif},bold:true,below:6pt)
  }
  if uu.len()>0{
   let ds=uu.map(u=>[#if units.len()>1{n(u)+(if en{". "}else{"．"})}#if en{tr(u)}else{u}]).join(if en{"; "}else{"；"})
   cz(if en{[(#ds)]}else{[（#ds）]},9pt,if en{latin-serif}else{zh-serif},below:10pt)
  }
 }
 let field(t,v)=if p(v){[#strong(t)#v];parbreak()}
 let abs(en:false)={
  let keys=if en{("aim_en","method_en","result_en","close_en")}else{("aim","method","result","close")}
  let tags=if en{("Objective: ","Methods: ","Results: ","Conclusions: ")}else{("目的：","方法：","结果：","结论：")}
  let ps=keys.zip(tags).filter(((k,t))=>p(f(k))).map(((k,t))=>[#t#f(k)])
  if ps.len()>0{ps.join(if en{[ ]}else{[　]})}else{s(if en{"abstract-en"}else{"abstract"})}
 }
 set document(title:meta.title,author:authors.map(a=>a.name))
 set columns(gutter:21.25pt)
 set page(columns:2,width:595.3pt,height:841.9pt,margin:(left:56.7pt,right:48.2pt,top:48.2pt,bottom:56.7pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:5.1pt,spacing:5.1pt,justify:true,first-line-indent:(amount:2em,all:true))
 let h1=counter("sscae-1")
 let h2=counter("sscae-2")
 let h3=counter("sscae-3")
 let h4=counter("sscae-4")
 show heading:x=>{
  set par(first-line-indent:if x.level < 3{0pt}else{(amount:2em,all:true)},justify:false)
  if x.level==1{h1.step();h2.update(0);h3.update(0);h4.update(0)}
  else if x.level==2{h2.step();h3.update(0);h4.update(0)}
  else if x.level==3{h3.step();h4.update(0)}
  else if x.level==4{h4.step()}
  let sz=if x.level==1{12pt}else{10.5pt}
  block(width:100%,sticky:true,above:if x.level==1{15.6pt}else{5.1pt},below:if x.level==1{15.6pt}else{5.1pt},context {
   let k=if x.level==1{h1.display("一、")}else if x.level==2{h2.display("（一）")}else if x.level==3{h3.display("1．")}else if x.level==4{h4.display("（1）")}
   text(font:if x.level < 3{zh-sans}else{zh-serif},size:sz,top-edge:sz,bottom-edge:0pt,weight:if x.level == 1{"bold"}else{"regular"},[#k#x.body])
  })
 }
 set math.equation(numbering:"(1)")
 set footnote(numbering:"①")
 show footnote.entry:set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.65em)])
 show figure.caption:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.caption:set align(center)
 set table(stroke:none,align:center,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:9pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 let front={
 {
  set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  if named{
   let revision=(if p(f("contact")){[修改稿件联系人姓名：#f("contact")]},if p(f("phone")){[手机：#f("phone")]},if p(f("email")){[Email：#f("email")]}).filter(p)
   if revision.len()>0{
    block(below:11pt,text(font:zh-sans,size:14pt,top-edge:14pt,bottom-edge:0pt,revision.join([　])))
   }
  }
  cz(meta.title,22pt,zh-serif,bold:true,below:14pt)
  names()
  field("摘要：",abs())
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  let codes=(if p(f("clc")){[中图分类号：#f("clc")]},if p(f("document_code")){[文献标识码：#f("document_code")]}).filter(p)
  if codes.len()>0{par(codes.join([　]))}
  if p(f("title_en")) or p(abs(en:true)) or meta.keywords_en_list.len()>0{
   v(12pt)
   set text(font:latin-serif,lang:"en")
   if p(f("title_en")){cz(f("title_en"),22pt,latin-sans,below:14pt)}
   names(en:true)
   field("Abstract: ",abs(en:true))
   if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
  }
 }
 v(13pt)
 }
 context{
  if measure(front,width:490.4pt).height+16pt>737.0pt{
   set page(columns:1)
   front
   set page(columns:2)
  }else{place(top,scope:"parent",float:true,clearance:0pt,front)}
 }
 {
  slots.body
  if p(s("appendix")){block(sticky:true,above:7pt,text(font:zh-sans,[附录]));s("appendix")}
  if named and p(s("acknowledgements")){s("acknowledgements")}
  {
   set text(size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
   if p(f("conflict")){block(sticky:true,[利益冲突声明]);par(f("conflict"))}
   if named{
    field("通讯作者：",f("corresponding_zh"))
    field("资助项目：",f("funding"))
    set text(font:latin-serif,lang:"en")
    field("Corresponding author: ",f("corresponding_en"))
    field("Funding project: ",f("funding_en"))
   }
  }
  if slots.bibliography not in (none,[]){
   block(sticky:true,above:8pt,text(font:zh-sans,[参考文献]))
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
   let translations=if p(f("translated_refs")){f("translated_refs").split("\n")}else{()}
   slots.at("bib_manual", default: none)
   for e in slots.bib_entries{
    block(width:100%,breakable:true,below:4.5pt,{
     if e.target!=none{[#metadata(none)#label(e.target)]}
     if e.label!=none{[#e.label#h(.4em)]}
     e.body
     if e.lang=="zh" and e.key!=""{
      let k=e.key+"="
      let v=translations.find(l=>l.starts-with(k))
      if v!=none{block(inset:(left:15pt),above:3pt,text(font:latin-serif,lang:"en",v.slice(k.len())))}
     }
    })
   }
  }
 }
}
