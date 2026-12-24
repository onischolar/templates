#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named{meta.authors}else{()}
 let has(v)=v!=none and v!="" and v!=[]
 let f(k)=meta.at(k,default:none)
 let S(k)=slots.at(k,default:[])
 let title-only=named and f("output")=="title"
 set page(paper:"a4",margin:(x:20mm,y:25.4mm),header:none,footer:none,numbering:none)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set text(font:(latin-serif,zh-serif).flatten(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:4.5pt,spacing:4.5pt,justify:true,first-line-indent:(amount:2em,all:true))
 set heading(numbering:(..p)=>{
  let a=p.pos()
  if a.len()==1{numbering("一、",a.first())}
  else if a.len()==2{numbering("（一）",a.last())}
  else{none}
 })
 show heading:it=>block(sticky:true,above:if it.level==1{10pt}else{6pt},below:4.5pt,
  text(font:if it.level<=2{zh-sans}else{zh-serif},weight:"bold",if it.level<=2{it}else{it.body}))
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.5em)])
 show figure.caption:set text(size:9pt,font:zh-fangsong)
 show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt,spacing:3pt)
 show figure.caption:set align(center)
 show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
 let header(t,sz:17pt,face:zh-sans)={
  set text(font:face,size:sz,weight:"bold",top-edge:sz,bottom-edge:0pt)
  set par(leading:6pt,spacing:6pt,first-line-indent:0pt,justify:false)
  align(center,block(sticky:true,above:4pt,below:9pt,t))
 }
 let field(label,v)=if has(v){block(above:4.5pt,below:4.5pt,[#strong(label)#v])}
 let sec(t)=block(sticky:true,above:10pt,below:4.5pt,text(font:zh-sans,weight:"bold",t))
 let nt=<mue-ordinary-note>
 set footnote.entry(separator:none,clearance:0pt,gap:0pt)
 show footnote.entry:it=>none
 let nota(v)=if v<=20{str.from-unicode(0x245f+v)}else{"("+str(v)+")"}
 if named {
  set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt,justify:false)
  header(meta.title)
  if authors.len()>0{
   align(center,block(above:6pt,below:5pt,authors.map(a=>a.name).join("　")))
   let e=authors.map(a=>a.at("name_en",default:none)).filter(has)
   if e.len()>0{align(center,block(above:4.5pt,below:6pt,text(font:latin-serif,e.join(", "))))}
   field("工作单位：",authors.filter(a=>a.affiliation_list.len()>0).map(a=>[#a.name：#a.affiliation_list.map(u=>u.name).dedup().join("；")]).join("；"))
  }
  field("通信地址：",f("address"))
  field("联系电话：",f("phone"))
  field("电子邮箱：",f("email"))
  field("作者简介：",f("bio"))
  field("课题信息：",f("funding"))
  if has(S("acknowledgements")){S("acknowledgements")}
 }
 if not title-only{
  if named{pagebreak(weak:true)}
  set page(columns:2)
  set columns(gutter:10mm)
  let front={
   set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
   header(meta.title)
   field("摘要：",S("abstract"))
   if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  v(5pt)
  }
  place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,front))
  [
   #{
    set footnote(numbering:nota)
    show figure.where(scope:"parent"):f=>{
  show footnote:n=>[#metadata(n.location()) <mue-float-note>#n]
  f
 }
 show footnote:it=>{
     [#metadata((it.body,it.location()))#nt]
     context{
      let p=query(nt).map(n=>n.value.first()).dedup().position(n=>n==it.body)
      if p!=none{super(nota(p+1))}
     }
    }
    slots.body
    if has(S("appendix")){sec[附录];S("appendix")}
   }
   #{
    set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt)
    context{
     let notes=query(nt)
     let floats=query(<mue-float-note>).map(n=>n.value)
     let items=notes.map(n=>n.value.first()).dedup()
     let ordinary=notes.filter(n=>n.value.last() not in floats).map(n=>n.value.first()).dedup()
     if ordinary.len()>0{sec[注释];for n in ordinary{block(above:4.5pt,below:4.5pt,[#nota(items.position(x=>x==n)+1) #n])}}
    }
    if slots.at("bibliography",default:none) not in (none,[]){sec[参考文献];render-bib(slots.bibliography)}
   }
  ]
  if has(S("abstract-en")){
   pagebreak(weak:true)
   set page(columns:1)
   set text(font:latin-serif,lang:"en")
   set par(leading:4.5pt,spacing:4.5pt,first-line-indent:0pt,justify:false)
   if has(f("title_en")){header(f("title_en"),sz:13pt,face:latin-serif)}
   field("Abstract: ",S("abstract-en"))
   if meta.keywords_en_list.len()>0{field("Key words: ",meta.keywords_en_list.join("; "))}
  }
 }
}
