
#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 show footnote.entry:_=>[]
 set footnote.entry(separator:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:7.5pt,spacing:7.5pt,justify:true)
 let ok(x)=x!=none and x!=[] and x!=""
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let people=if meta.is_blind{()}else{meta.authors}
 let al(x)=x.affiliation_list.filter(u=>ok(u.name))
 let units=people.map(x=>al(x).map(u=>u.name)).flatten().dedup()
 let u-num(x)=units.position(y=>y==x)+1
 let u-en(x)={
  let row=people.map(al).flatten().find(y=>y.name==x and ok(y.at("name_en",default:none)))
  if row!=none{row.name_en}
 }
 let linked(x,en:false)={
  let us=al(x).map(v=>v.name).dedup().filter(u=>not en or u-en(u)!=none)
  if units.len()>1 and us.len()>0{super(us.map(v=>str(u-num(v))).join(","))}
 }
 let mid(x,z:12pt,font:zh-serif,bold:false)=if ok(x){
  block(sticky:true,width:100%,below:8pt,{
   set par(first-line-indent:0pt,justify:false)
   align(center,text(font:font,size:z,top-edge:z,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},x))
  })
 }
 let p(t,x)=if ok(x){par([#t#x])}
 if m("manuscript_stage")=="revised"{par(strong[修改稿])}
 mid(meta.title,z:17pt,bold:true)
 mid(m("title_en"),z:14pt,font:latin-serif,bold:true)
 if people.len()>0{
  mid(people.map(x=>[#x.name#linked(x)]).join("，"))
  if units.len()>0{
   mid([（#units.map(x=>[#if units.len()>1{super(str(u-num(x)))}#x]).join("；")）],z:10.5pt)
  }
  let en=people.filter(x=>ok(x.at("name_en",default:none)))
  if en.len()>0{
   mid(en.map(x=>[#x.name_en#linked(x,en:true)]).join(", "),z:10.5pt,font:latin-serif)
   let roster=en.map(x=>al(x).map(u=>u.name)).flatten().dedup()
   mid(units.filter(x=>x in roster and u-en(x)!=none).map(x=>[#if units.len()>1{super(str(u-num(x)))}#u-en(x)]).join("; "),z:10.5pt,font:latin-serif)
  }
 }
 {
  set par(first-line-indent:0pt)
  p(strong[摘要：],s("abstract"))
  p(strong[关键词：],meta.keywords_list.join("；"))
  {
   set text(font:latin-serif,lang:"en")
   p(strong[Abstract: ],s("abstract-en"))
   p(strong[Keywords: ],meta.keywords_en_list.join("; "))
  }
  if not meta.is_blind{
   p([基金项目：],m("funding"))
   p([获奖情况：],m("award"))
  }
  p([中图分类号：],m("clc"))
  p([文献标识码：],m("document_code"))
 }
 set heading(numbering:"1.1")
 show heading:x=>block(width:100%,sticky:true,above:11pt,below:7.5pt,{
  set par(first-line-indent:0pt,justify:false)
  text(weight:"bold",x)
 })
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.6em))
 show figure.caption:set par(first-line-indent:0pt,leading:7.5pt,spacing:7.5pt)
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):set block(sticky:true)
 let priv=counter("supr-note")
 let lid(part,n)=label("supr-"+part+"-"+str(n))
 {
  show footnote:f=>{
   priv.step()
   context{
    let i=priv.get().first()
    [#metadata((i,f.body)) <supr-record>#metadata(none)#lid("mark",i)#link(lid("note",i),super(numbering("①",i)))]
   }
  }
  s("body")
  if ok(s("appendix")){par(strong[附录]);s("appendix")}
 }
 let sec(x)=block(width:100%,sticky:true,above:11pt,below:7.5pt,{
  set par(first-line-indent:0pt,justify:false)
  strong(x)
 })
 if not meta.is_blind and ok(s("acknowledgements")){sec([致谢]);s("acknowledgements")}
 context{
  let ns=query(<supr-record>)
  if ns.len()>0{
   sec([注释])
   set par(first-line-indent:0pt,hanging-indent:1.3em)
   for n in ns{
    let (i,body)=n.value
    par([#metadata(none)#lid("note",i)#link(lid("mark",i),numbering("①",i))#h(.5em)#body])
   }
  }
 }
 if (slots.bibliography not in (none,[])){
  sec([参考文献])
  render-bib(slots.at("bib_manual", default: none), leading: 7.5pt, entry-spacing: 7.5pt, hanging-indent: 16pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:16pt,leading:7.5pt,entry-spacing:7.5pt)}
 }
 if not meta.is_blind{
  set par(first-line-indent:0pt)
  let corr=people.find(x=>x.name==m("contact_author"))
  if corr!=none{p([通信作者：],corr.name)}
  p([作者简介：],m("bio"))
  p([通信地址及电话：],m("address"))
  let mail=if ok(m("issuer_email")){m("issuer_email")}else if corr!=none{corr.at("email",default:none)}else{people.map(x=>x.at("email",default:none)).filter(ok).dedup().join("；")}
  p([E-mail: ],mail)
 }
}
