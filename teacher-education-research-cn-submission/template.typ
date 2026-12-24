#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(v)=v!=none and v!="" and v!=[]
 let w=10.29pt
 let g=5.43pt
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
    #if units.len()>1 and us.len()>0{super(us.map(n).join(","))}]).join(if english{", "}else{"，"}),size:if english{w}else{13.68pt},font:if english{latin-serif}else{zh-kai},below:7pt)
  }
  if view.len()>0{
   let z=view.map(u=>[#if units.len()>1{n(u)+". "}#if english{en(u)}else{u}]).join(if english{"; "}else{"；"})
   linebox(if english{[(#z)]}else{[（#z）]},size:if english{mini}else{w},font:if english{latin-serif}else{zh-fangsong})
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set columns(gutter:20.5pt)
 set page(columns:2,paper:"a4",margin:(left:55.4pt,right:55.4pt,top:105pt,bottom:82pt),numbering:none,header:none,footer:none)
 set text(font:zh-serif,size:w,top-edge:w,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:29%,stroke:.4pt),clearance:8pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(size:mini,top-edge:mini,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt)
 let c1=counter("gdsz1")
 let c2=counter("gdsz2")
 let c3=counter("gdsz3")
 let c4=counter("gdsz4")
 show heading:x=>{
  if x.level==1{c1.step();c2.update(0);c3.update(0);c4.update(0)}
  else if x.level==2{c2.step();c3.update(0);c4.update(0)}
  else if x.level==3{c3.step();c4.update(0)}else{c4.step()}
  block(sticky:true,above:6pt,below:4pt,pad(left:21pt,context {
   let k=if x.level==1{c1.display("一、")}else if x.level==2{c2.display("（一）")}else if x.level==3{c3.display("1.")}else{c4.display("（1）")}
   let z=if x.level==1{11.84pt}else{w}
   text(font:if x.level <= 2{zh-sans}else{zh-serif},size:z,top-edge:z,bottom-edge:0pt,weight:if x.level <= 2{"bold"}else{"regular"},[#k#x.body])
  }))
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):it=>context {
  let selector=f("wide_tables")
  let i=counter(figure.where(kind:table)).get().at(0,default:1)
  if p(selector) and str(i) in selector.split(regex("[,，、;； \n]+")){
   place(top+center,scope:"parent",float:true,clearance:7pt,it)
  }else{it}
 }
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-sans,weight:"bold",size:mini,top-edge:mini,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
 set table(stroke:(x,y)=>(left:if x==0{none}else{.33pt},right:none,top:if y==0{.76pt}else{.33pt},bottom:none),align:center,inset:(x:3pt,y:2.5pt))
 show table:t=>{
  if t.children.any(x=>x.func() in (table.hline,table.vline)){t}
  else{table(columns:t.columns,rows:t.rows,align:t.align,inset:t.inset,stroke:t.stroke,..t.children,table.hline(stroke:.76pt))}
 }
 show table.cell:set text(size:mini,top-edge:mini,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.3pt,spacing:4.3pt)
 set math.equation(numbering:"(1)")
 let title-notes=if not meta.is_blind{
  let notes=()
  if p(f("funding")){notes.push([#black[［基金项目］]#f("funding")])}
  if p(f("bio")){notes.push([#black[［作者简介］]#f("bio")])}
  if notes.len()>0{notes.map(par).join()}
 }
 let front={
 v(30.7pt)
 linebox(meta.title,size:20.67pt,font:zh-sans,weight:"bold",below:18pt)
 if p(f("subtitle")){linebox(f("subtitle"),size:14pt,font:zh-sans,below:12pt)}
 author-unit()
 let abstract(k,words,english:false,classification:false)=pad(x:21pt,{
  set text(font:if english{latin-serif}else{zh-serif},size:mini,top-edge:mini,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt,justify:true)
  if p(s(k)){par([#if english{strong[Abstract: ]}else{black[［摘要］]}#s(k)])}
  if words.len()>0{par([#if english{strong[Keywords: ]}else{black[［关键词］]}#words.join(if english{"; "}else{"；"})])}
  if classification and p(f("clc")){par([#black[［中图分类号］]#f("clc")])}
 })
 v(18pt)
 abstract("abstract",meta.keywords_list,classification:true)
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(21pt)
  if p(f("title_en")){linebox(f("title_en"),size:13.68pt,font:latin-serif,weight:"bold",below:10pt)}
  author-unit(english:true)
  v(9pt)
  abstract("abstract-en",meta.keywords_en_list,english:true)
 }

 v(14pt)
 }
 let notes-panel=if title-notes not in (none,[]){block(width:100%,{line(length:29%,stroke:.4pt);set text(size:mini,top-edge:mini,bottom-edge:0pt);set par(first-line-indent:0pt,leading:5.42pt,spacing:5.42pt);title-notes})}else{[]}
 context{
  if measure(front,width:484.5pt).height+measure(notes-panel,width:484.5pt).height+16pt>654.9pt{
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
  s("body")
  if p(s("appendix")){block(sticky:true,above:g,black[附录]);s("appendix")}
  if not meta.is_blind and p(s("acknowledgements")){block(sticky:true,above:g,black[致谢]);s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
   block(sticky:true,above:g,below:4pt,black[［参考文献］])
   set text(size:mini,top-edge:mini,bottom-edge:0pt)
   manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,hanging-indent:23.5pt,leading:5.82pt,entry-spacing:5.82pt)
  }
 }
}
