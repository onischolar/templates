#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let w=10.29pt
 let g=5.92pt
 let mini=8.83pt
 let black(x)=text(font:zh-sans,weight:"bold",x)
 let linebox(x,size:w,font:zh-serif,weight:"regular",above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:g,spacing:g,justify:false)
  align(center,text(font:font,weight:weight,size:size,top-edge:size,bottom-edge:0pt,x))
 })
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let an(x)=x.affiliation_list.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(v=>v==u)+1)
 let en(u)={
  let v=raw.find(z=>z.name==u and p(z.at("name_en",default:none)))
  if v!=none{v.name_en}
 }
 let author-unit(english:false)={
  let aa=if english{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let attached=aa.map(an).flatten().dedup()
  let view=units.filter(u=>u in attached and (not english or p(en(u))))
  if aa.len()>0{
   linebox(aa.map(x=>[#if english{x.name_en}else{x.name}#let us=an(x).filter(u=>u in view)
    #if units.len()>1 and us.len()>0{super(us.map(n).join(","))}]).join(if english{", "}else{"，"}),size:w,font:if english{latin-serif}else{zh-kai},below:7pt)
  }
  if view.len()>0{
   let z=view.map(u=>[#if units.len()>1{n(u)+". "}#if english{en(u)}else{u}]).join(if english{"; "}else{"；"})
   if english{
    for (i,u) in view.enumerate(){
     linebox([#if i==0{[(]}#if units.len()>1{n(u)+". "}#en(u)#if i==view.len()-1{[)]}],size:w,font:latin-serif)
    }
   }else{linebox([（#z）],size:mini)}
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(columns:2,paper:"a4",margin:(left:48.31pt,right:48.31pt,top:70pt,bottom:51pt),numbering:none,header:none,footer:none)
 set text(font:zh-serif,size:w,top-edge:w,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.4pt),clearance:8pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:mini,top-edge:mini,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt)
 let c1=counter("yuan1")
 let c2=counter("yuan2")
 let c3=counter("yuan3")
 let c4=counter("yuan4")
 show heading:x=>{
  if x.level==1{c1.step();c2.update(0);c3.update(0);c4.update(0)}
  else if x.level==2{c2.step();c3.update(0);c4.update(0)}
  else if x.level==3{c3.step();c4.update(0)}else{c4.step()}
  block(sticky:true,above:8pt,below:5.9pt,pad(left:21pt,context {
   let k=if x.level==1{c1.display("一、")}else if x.level==2{c2.display("（一）")}else if x.level==3{c3.display("1.")}else{c4.display("（1）")}
   let z=w
   text(font:if x.level==1{zh-sans}else if x.level==2{zh-kai}else{zh-serif},size:z,top-edge:z,bottom-edge:0pt,weight:if x.level==1{"bold"}else{"regular"},[#k#x.body])
  }))
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:it=>context {
  let selector=f("wide_objects")
  let i=counter(figure.where(kind:it.kind)).get().at(0,default:1)
  let k=if it.kind==table{"表"}else{"图"}
  if p(selector) and k+str(i) in selector.split(regex("[,，、;； \n]+")){
   place(top+center,scope:"parent",float:true,clearance:7pt,it)
  }else{it}
 }
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,weight:"bold",size:mini,top-edge:mini,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
 set table(stroke:.35pt,align:center,inset:(x:3pt,y:3.5pt))
 show table.cell:set text(size:mini,top-edge:mini,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 set math.equation(numbering:"(1)")
 set columns(gutter:21pt)
 let notes=()
  if p(f("funding")){notes.push([#black[【基金项目】]#f("funding")])}
  if p(f("bio")){notes.push([#black[【作者简介】]#f("bio")])}
 place(top,scope:"parent",float:true,clearance:0pt,{
 v(38.6pt)
 linebox(meta.title,size:19.7pt,font:zh-sans,weight:"bold",below:18.5pt)
 if p(f("subtitle")){linebox(f("subtitle"),size:14pt,font:zh-sans,below:10pt)}
 author-unit()
 v(26pt)
 pad(x:29.8pt,{
  set text(font:zh-kai,size:mini,top-edge:mini,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7.28pt,spacing:7.28pt,justify:true)
  if p(s("abstract")){par([#black[【摘　要】]#s("abstract")])}
  if meta.keywords_list.len()>0{par([#black[【关键词】]#meta.keywords_list.join("；")])}
  if p(f("clc")){par([#black[【中图分类号】]#f("clc")])}
 })

 v(14pt)
 })
 if not meta.is_blind and notes.len()>0{place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
   set text(font:zh-serif,size:mini,top-edge:mini,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt,justify:false)
   line(length:29%,stroke:.4pt);v(4pt)
   notes.map(par).join()
  }))}
 {
  s("body")
  if p(s("appendix")){block(sticky:true,above:g,black[附录]);s("appendix")}
  if not meta.is_blind and p(s("acknowledgements")){block(sticky:true,above:g,black[致谢]);s("acknowledgements")}
  if (slots.bibliography not in (none,[])){
   block(sticky:true,above:g,below:4pt,black[【参考文献】])
   set text(size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
   render-bib((slots.at("bib_manual", default: none)), leading: 4.76pt, entry-spacing: 4.76pt, hanging-indent: 16pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:16pt,leading:4.76pt,entry-spacing:4.76pt)}
  }
 }
 let endmatter={
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(20pt)
  if p(f("title_en")){linebox(f("title_en"),size:12pt,font:latin-serif,weight:"bold",below:9pt)}
  author-unit(english:true)
  v(10pt)
  pad(x:18pt,{
   set text(font:latin-serif,size:mini,top-edge:mini,bottom-edge:0pt,lang:"en")
   set par(first-line-indent:0pt,leading:6.84pt,spacing:6.84pt,justify:true)
   if p(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
   if meta.keywords_en_list.len()>0{par([#strong[Keywords:] #meta.keywords_en_list.join("; ")])}
  })
 }
 if not meta.is_blind and p(f("contacts")){
  block(sticky:true,above:8pt,black[作者联系方式])
  for line in f("contacts").split("\n"){if p(line){par(text(line))}}
 }
 }
 context{
  if measure(endmatter,width:210mm - 2 * 48.31pt).height > 297mm - 70pt - 51pt {set page(columns:1);endmatter}
  else if endmatter!=[]{place(bottom,scope:"parent",float:true,clearance:0pt,endmatter)}
 }
}
