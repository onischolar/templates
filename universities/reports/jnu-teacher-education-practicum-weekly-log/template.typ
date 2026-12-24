#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let blind=meta.is_blind
  let names=if blind{()}else{meta.authors.map(a=>a.name)}
  let get(k)=meta.at(k,default:"")
  let field(k)=if blind{""}else{get(k)}
  let slot(k)=slots.at(k,default:[])
  set document(title:meta.title,author:names)
  set text(font:zh-serif+latin-serif,size:16pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:0pt,spacing:12pt,leading:12pt)
  set heading(numbering:"1.1")
  show heading: it=>block(above:8pt,below:5pt,sticky:true,text(it,weight:"bold",size:16pt))
  show figure.where(kind:image):set figure(supplement:[图],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10.5pt)
  let b(t)=text(t,weight:"bold",font:zh-sans)
  let cent(c,s)=align(center,text(c,size:s,weight:"bold",font:zh-sans))
  set page(paper:"a4",margin:(x:31.75mm,y:27.5mm),numbering:none,header:none,footer:none)
  set text(size:12pt)
  set par(leading:12pt,spacing:12pt)
  let line-field(k)=if field(k)==""{box(line(length:102pt,stroke:.5pt))}else{underline(field(k))}
  [附件1：]
  align(center,text([暨南大学文学院师范教育实习周记],size:16pt,weight:"bold"))
  [实习单位：#line-field("site")]
  parbreak()
  [实习地点：#line-field("location")]
  parbreak()
  [实习日期：#line-field("date")]
  block(sticky:true,b([一、当周实习工作主要内容：]))
  slots.body
  if slots.body==[]{v(128pt)}
  block(sticky:true,b([二、当周实习工作的思考与收获：]))
  slot("reflection")
  if slot("reflection")==[]{v(114pt)}
  if not blind{align(right,[实习生(签名)：#box(line(length:100pt,stroke:.5pt))]);if names.len()>0{align(right,names.join("、"))}}
  if slots.bibliography not in (none,[]){render-bib(slots.bibliography,size:10.5pt,leading:5.5pt,entry-spacing:5.5pt)}
}
