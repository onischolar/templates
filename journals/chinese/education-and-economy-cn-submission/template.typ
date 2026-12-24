#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let authors=if meta.is_blind{()}else{meta.authors}
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let just(s)=s.filter(p)
 let raw=authors.map(a=>a.affiliation_list).flatten()
 let own(a)=a.affiliation_list.map(u=>u.name).filter(p).dedup()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(x=>x==u)+1)
 let tr(u)={
  let e=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if e!=none{e.name_en}
 }
 let sz=10.29pt
 let gap=6.31pt
 let bold(t)=text(font:zh-sans,weight:"bold",t)
 let center-line(t,size:sz,font:zh-serif,above:0pt,below:0pt,weight:"regular")=block(width:100%,above:above,below:below,sticky:true,{
  set par(leading:gap,spacing:gap,first-line-indent:0pt,justify:false)
  align(center,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:weight,t))
 })
 let field(label,x,face:zh-serif)=if p(x){par([#text(font:face,weight:"bold",label)：#x])}
 let names(en:false)={
  let who=if en{authors.filter(a=>p(a.at("name_en",default:none)))}else{authors}
  let in-use=who.map(own).flatten().dedup()
  let shown=units.filter(u=>u in in-use and (not en or p(tr(u))))
  let family=if en{latin-serif}else{zh-fangsong}
  let duo(v)=v.filter(u=>u in shown)
  if who.len()>0{
   center-line(who.map(a=>[#if en{a.name_en}else{a.name}#if units.len()>1 and duo(own(a)).len()>0{super(duo(own(a)).map(n).join(","))}]).join(if en{", "}else{"，"}),size:if en{11.74pt}else{13.68pt},font:family,below:12pt)
  }
  if shown.len()>0{
   let line=shown.map(u=>[#if units.len()>1{n(u)+". "}#if en{tr(u)}else{u}]).join(if en{"; "}else{"；"})
   center-line(if en{[(#line)]}else{[（#line）]},font:family,size:if en{10.77pt}else{11.74pt},below:16pt)
  }
 }
 set document(title:meta.title,author:authors.map(a=>a.name))
 set columns(gutter:19pt)
 set page(columns:2,width:612.28pt,height:858.9pt,margin:(left:51.4pt,right:50.1pt,top:74.6pt,bottom:58pt),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:zh-serif,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),leading:gap,spacing:gap,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.38pt),clearance:8pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt)
 let h1=counter("jyji-1")
 let h2=counter("jyji-2")
 let h3=counter("jyji-3")
 let h4=counter("jyji-4")
 show heading:x=>{
  set par(first-line-indent:(amount:2em,all:true),justify:false)
  if x.level==1{h1.step();h2.update(0);h3.update(0);h4.update(0)}
  else if x.level==2{h2.step();h3.update(0);h4.update(0)}
  else if x.level==3{h3.step();h4.update(0)}
  else{h4.step()}
  block(width:100%,sticky:true,above:gap,below:gap,context {
   let seq=if x.level==1{h1.display("一、")}else if x.level==2{h2.display("（一）")}else if x.level==3{h3.display("1.")}else{h4.display("(1)")}
   let face=if x.level==1{zh-sans}else if x.level==2{zh-kai}else{zh-serif}
   text(font:face,weight:if x.level==1{"bold"}else{"regular"},[#seq#x.body])
  })
 }
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.65em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-serif,size:9.2pt,top-edge:9.2pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
 set table(align:center,stroke:none,inset:(x:3pt,y:2.5pt))
 show table.cell:set text(size:9.2pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(e=>e.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 let title-notes=if not meta.is_blind{
  let notes=just((if p(f("funding")){[#bold[基金项目]：#f("funding")]},if p(f("bio")){[#bold[作者简介]：#f("bio")]}))
  if notes.len()>0{notes.map(par).join()}
 }
 let front={
 v(60pt)
 center-line(meta.title,size:19.7pt,font:zh-sans,weight:"bold",below:16pt)
 if p(f("subtitle")){center-line(f("subtitle"),size:15.5pt,font:zh-sans,below:12pt)}
 names()
 pad(left:12pt,{
  set text(font:zh-fangsong)
  field("摘　要",s("abstract"),face:zh-sans)
  if meta.keywords_list.len()>0{field("关键词",meta.keywords_list.join("；"),face:zh-sans)}
 })

 v(16pt)

 }
 let notes-panel=if title-notes not in (none,[]){block(width:100%,{line(length:29%,stroke:.38pt);set text(size:8.83pt,top-edge:8.83pt,bottom-edge:0pt);set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt);title-notes})}else{[]}
 context{
  if measure(front,width:510.78pt).height+measure(notes-panel,width:510.78pt).height+16pt>726.3pt{
   set page(columns:1)
   front
   notes-panel
   set page(columns:2)
  }else{
   place(top,scope:"parent",float:true,clearance:0pt,front)
   if notes-panel!=[]{place(bottom,scope:"parent",float:true,clearance:8pt,notes-panel)}
  }
 }
 {
  slots.body
  if p(s("appendix")){block(sticky:true,bold[附录]);s("appendix")}
  if not meta.is_blind and p(s("acknowledgements")){field("致谢",s("acknowledgements"),face:zh-sans)}
  if slots.bibliography not in (none,[],[ ]){
   block(sticky:true,above:9pt,bold[参考文献])
   set text(size:8.73pt,top-edge:8.73pt,bottom-edge:0pt)
   {slots.at("bib_manual", default: none);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:17pt,leading:4.3pt,entry-spacing:4.3pt)}}
  }
 }
 let back={
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(20pt)
  set text(font:latin-serif,lang:"en")
  if p(f("title_en")){center-line(f("title_en"),size:13.68pt,font:latin-serif,weight:"bold",below:10pt)}
  names(en:true)
  if p(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par([#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
 }
 if not meta.is_blind{
  let details=just((if p(f("contact")){[通信地址：#f("contact")]},if p(f("postal")){[邮编：#f("postal")]},if p(f("phone")){[电话：#f("phone")]},if p(f("email")){[电子信箱：#f("email")]}))
  if details.len()>0{v(gap);par(details.join([；]))}
 }
 }
 if back!=[]{
  set page(columns:1)
  back
 }
}
