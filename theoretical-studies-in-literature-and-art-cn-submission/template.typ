#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 show footnote.entry: _=>[]
 set footnote.entry(separator:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
 let ok(x)=x!=none and x!="" and x!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(l,b)=if ok(b){par([#l#b])}
 let centerline(b,size:12pt,face:zh-serif,bold:false,above:7pt,below:7pt)=if ok(b){
  block(width:100%,sticky:true,above:above,below:below,{
   set par(first-line-indent:0pt,justify:false)
   align(center,text(font:face,size:size,weight:if bold{"bold"}else{"regular"},b))
  })
 }
 let title-zh()=centerline(meta.title,size:16pt,bold:true)
 let title-en()=centerline(m("title_en"),size:14pt,face:latin-serif,bold:true)
 let zh-summary()={
  set par(first-line-indent:0pt)
  p([摘要：],s("abstract"))
  p([关键词：],meta.keywords_list.join("；"))
 }
 let en-summary()={
  set text(font:latin-serif,lang:"en")
  set par(first-line-indent:0pt)
  p([Abstract: ],s("abstract-en"))
  p([Keywords: ],meta.keywords_en_list.join("; "))
 }
 let authors=if meta.is_blind{()}else{meta.authors}
 let au(x)=x.affiliation_list.filter(u=>ok(u.name))
 let units=authors.map(x=>au(x).map(u=>u.name)).flatten().dedup()
 let n(u)=units.position(k=>k==u)+1
 let enname(u)={
  let v=authors.map(au).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if v!=none{v.name_en}
 }
 let amark(x,en:false)=if units.len()>1{
  let v=au(x).map(u=>u.name).dedup().filter(u=>not en or enname(u)!=none)
  if v.len()>0{super(v.map(u=>str(n(u))).join(","))}
 }
 if authors.len()>0 or (not meta.is_blind and ("author_bio","author_bio_en","contact","contact_en","funding","funding_en").any(k=>ok(m(k)))){
  title-zh()
  {
   set par(first-line-indent:0pt)
   p([作者姓名：],authors.filter(x=>ok(x.name)).map(x=>[#x.name#amark(x)]).join("；"))
   p([工作单位：],units.map(u=>[#if units.len()>1{super(str(n(u)))}#u]).join("；"))
  }
  zh-summary()
  {
   set par(first-line-indent:0pt)
   p([作者简介：],m("author_bio"))
   p([通信地址：],m("contact"))
   let mails=authors.map(a=>a.at("email",default:none)).filter(ok).dedup()
   p([电子邮箱：],mails.join("；"))
   p([资助项目：],m("funding"))
  }
  title-en()
  {
   set text(font:latin-serif,lang:"en")
   set par(first-line-indent:0pt)
   let en-authors=authors.filter(a=>ok(a.at("name_en",default:none)))
   p([Authors: ],en-authors.map(a=>[#a.name_en#amark(a,en:true)]).join("; "))
   let active=en-authors.map(x=>au(x).map(u=>u.name)).flatten().dedup()
   p([Affiliations: ],units.filter(u=>u in active and enname(u)!=none).map(u=>[#if units.len()>1{super(str(n(u)))}#enname(u)]).join("; "))
  }
  en-summary()
  {
   set text(font:latin-serif,lang:"en")
   set par(first-line-indent:0pt)
   p([Author biography: ],m("author_bio_en"))
   p([Correspondence: ],m("contact_en"))
   p([Funding: ],m("funding_en"))
  }
  pagebreak(weak:true)
 }
 title-zh()
 zh-summary()
 title-en()
 en-summary()
 set heading(numbering:(..a)=>numbering(("一、","（一）","1.","（1）").at(calc.min(a.pos().len()-1,3)),a.pos().last()))
 show heading:h=>block(width:100%,above:12pt,below:8pt,sticky:true,{
  set par(first-line-indent:0pt,justify:false)
  text(weight:"bold",h)
 })
 let seq=counter("tsla-note")
 let tag(i)=numbering("①",i)
 let tip(which,i)=label("tsla-"+which+"-"+str(i))
 {
  show footnote:v=>{
   seq.step()
   context {
    let i=seq.get().first()
    [#metadata((i,v.body)) <tsla-note>#metadata(none)#tip("mark",i)#link(tip("note",i),super(tag(i)))]
   }
  }
  slots.body
  if ok(s("appendix")){centerline([附录]);s("appendix")}
 }
 let en-lines(k)={
  let v=m(k)
  if ok(v){
   set text(font:latin-serif,lang:"en")
   set par(first-line-indent:0pt,hanging-indent:1.3em)
   for line in v.split("\n").filter(x=>x!=""){par(line)}
  }
 }
 context {
  let notes=query(<tsla-note>)
  if notes.len()>0 or ok(m("notes_en")){
   centerline([注释#text(font:latin-serif)[\[Notes\]]])
   set par(first-line-indent:0pt,hanging-indent:1.3em,leading:12pt,spacing:12pt)
   for note in notes{
    let (i,body)=note.value
    par([#metadata(none)#tip("note",i)#link(tip("mark",i),tag(i))#h(.4em)#body])
   }
   en-lines("notes_en")
  }
 }
 if (slots.bibliography not in (none,[])) or ok(m("works_cited_en")){
  centerline([引用作品#text(font:latin-serif)[\[Works Cited\]]])
  {
   set par(first-line-indent:0pt)
   render-bib((slots.at("bib_manual", default: none)), leading: 8pt, entry-spacing: 8pt, hanging-indent: 18pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:8pt,entry-spacing:8pt)}
  }
  en-lines("works_cited_en")
 }
}
