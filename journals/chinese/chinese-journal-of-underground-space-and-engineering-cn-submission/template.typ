#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let own(x)=x.affiliation_list.map(u=>u.name).filter(p).dedup()
 let raw=a.map(x=>x.affiliation_list).flatten()
 let units=raw.map(u=>u.name).filter(p).dedup()
 let n(u)=str(units.position(x=>x==u)+1)
 let tr(u)={
  let r=raw.find(x=>x.name==u and p(x.at("name_en",default:none)))
  if r!=none{r.name_en}
 }
 let face=zh-serif
 let sz=10.5pt
 let g=5.5pt
 let get-lines(k)=if p(f(k)){f(k).split("\n")}else{()}
 let val(k,v)={
  let line=get-lines(k).find(x=>x.starts-with(v+"="))
  if line!=none{line.slice(v.len()+1)}
 }
 let cent(x,font:face,size:sz,bold:false,below:8pt,leading:g)=block(width:100%,sticky:true,below:below,{
  set par(first-line-indent:0pt,leading:leading,spacing:leading,justify:false)
  align(center,text(font:font,size:size,top-edge:size,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},x))
 })
 let field(tag,x)=if p(x){par([#tag#x])}
 let authors(en:false)={
  let aa=if en{a.filter(x=>p(x.at("name_en",default:none)))}else{a}
  let ua=aa.map(own).flatten().dedup()
  let shown=units.filter(u=>u in ua and (not en or p(tr(u))))
  if aa.len()>0{
   let names=aa.map(x=>{
    let ns=own(x).filter(u=>u in shown)
    [#if en{x.name_en}else{x.name}#if units.len()>1 and ns.len()>0{super(ns.map(n).join(", "))}]
   }).join(if en{", "}else{"，"})
   cent(names,font:if en{latin-serif}else{zh-kai},size:if en{10.5pt}else{14pt},below:7pt)
  }
  if shown.len()>0{
   let row=shown.map(u=>[#if units.len()>1{n(u)+". "}#if en{tr(u)}else{u}]).join(if en{"; "}else{"；"})
   cent(if en{[(#row)]}else{[（#row）]},font:if en{latin-serif}else{face},size:9pt,below:12pt,leading:7pt)
  }
 }
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(columns:2,paper:"a4",margin:(x:21.5mm,y:23.5mm),header:none,footer:none,numbering:none)
 set text(font:face,size:sz,lang:"zh",top-edge:sz,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),justify:true,leading:g,spacing:g)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:36%,stroke:.45pt),clearance:7pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(font:face,size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let h1=counter("dxkj-1")
 let h2=counter("dxkj-2")
 let h3=counter("dxkj-3")
 let h4=counter("dxkj-4")
 show heading:it=>{
  let un=it.level==1 and it.body.func()==text and it.body.text=="引言"
  if it.level==1{if not un{h1.step()};h2.update(0);h3.update(0);h4.update(0)}
  else if it.level==2{h2.step();h3.update(0);h4.update(0)}
  else if it.level==3{h3.step();h4.update(0)}
  else{h4.step()}
  set par(first-line-indent:0pt,justify:false)
  let xx=if it.level==1{14pt}else{sz}
  let font=if it.level==1{zh-kai}else if it.level==2{zh-sans}else{face}
  block(width:100%,sticky:true,above:if it.level==1{8pt}else{5.5pt},below:5.5pt,context{
   let label=if un{[0]}else if it.level==1{h1.display("1")}else if it.level==2{[#h1.display("1").#h2.display("1")]}else if it.level==3{h3.display("（1）")}else{h4.display("①")}
   text(font:font,weight:if it.level <= 2{"bold"}else{"regular"},size:xx,top-edge:xx,bottom-edge:0pt,[#label#h(.8em)#it.body])
  })
 }
 set math.equation(numbering:"（1）")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure:gfig=>context {
  let k=if gfig.kind==table{"表"}else{"图"}
  let no=counter(figure.where(kind:gfig.kind)).get().at(0,default:1)
  let step=text.size+par.leading
  if k+str(no) in get-lines("wide_floats"){
   place(top+center,scope:"parent",float:true,clearance:if gfig.kind==image{calc.max(step.to-absolute(),7pt)}else{7pt},gfig)
  }else if gfig.kind==image{
   if gfig.placement==none{set block(above:step,below:step);gfig}
   else{
    set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()))
    gfig
   }
  }else{gfig}
 }
 show figure.caption:x=>context {
  let tab=x.kind==table
  let no=x.counter.get().first()
  let k=(if tab{"表"}else{"图"})+str(no)
  let en=val("captions_en",k)
  block(sticky:x.kind == table,width:100%,above:4pt,below:4pt,{
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   align(center,{
    text(font:zh-sans,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt,[#k#h(1em)#x.body])
    if p(en){linebreak();text(font:latin-serif,size:9pt,weight:"bold",top-edge:9pt,bottom-edge:0pt,[#if tab{[Table]}else{[Fig.]} #no#h(.62em)#en])}
   })
  })
 }
 set table(stroke:none,align:center,inset:(x:3pt,y:3pt))
 show table.cell:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(v=>v.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 set columns(gutter:7mm)
 let notes=(if p(f("bio")){[#strong[作者简介：]#f("bio")]},if p(f("corresponding_zh")){[#strong[通讯作者：]#f("corresponding_zh")]},if p(f("funding")){[#strong[基金项目：]#f("funding")]}).filter(p)
 place(top,scope:"parent",float:true,clearance:0pt,{
 cent(meta.title,font:zh-sans,size:22pt,bold:true,below:12pt)
 authors()

 pad(x:20pt,{
  set text(font:zh-kai)
  set par(first-line-indent:(amount:2em,all:true),leading:g,spacing:g)
  field(text(font:zh-sans,weight:"bold",[摘要：]),s("abstract"))
  if meta.keywords_list.len()>0{field(text(font:zh-sans,weight:"bold",[关键词：]),meta.keywords_list.join("；"))}
  let codes=(if p(f("clc")){[中图分类号：#f("clc")]},if p(f("document_code")){[文献标识码：#f("document_code")]}).filter(p)
  if codes.len()>0{par(codes.join([　]))}
 })
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(11pt)
  set text(font:latin-serif,lang:"en")
  if p(f("title_en")){cent(f("title_en"),font:latin-serif,size:14pt,bold:true,below:10pt)}
  authors(en:true)
  field(strong("Abstract: "),s("abstract-en"))
  if meta.keywords_en_list.len()>0{field(strong("Keywords: "),meta.keywords_en_list.join("; "))}
 }
 v(12pt)
 })
 if named and notes.len()>0{place(bottom,scope:"parent",float:true,clearance:7pt,block(width:100%,{
   set text(font:face,size:8pt,top-edge:8pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
   line(length:36%,stroke:.45pt);v(4pt)
   notes.map(par).join()
  }))}
 {
  slots.body
  if p(s("appendix")){block(sticky:true,text(font:zh-sans,[附录]));s("appendix")}
  if named and p(s("acknowledgements")){s("acknowledgements")}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])){
   block(sticky:true,above:8pt,below:5pt,text(font:zh-sans,size:9pt,weight:"bold",[参考文献(References)]))
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
   render-bib((slots.at("bib_manual", default: none)))
   for e in slots.bib_entries{
    block(width:100%,breakable:true,below:5pt,{
     if e.target!=none{[#metadata(none)#label(e.target)]}
     let en=if e.lang=="zh" and e.key!=""{val("translated_refs",e.key)}
     pad(left:15pt,par(h(-15pt)+(if e.label!=none{[#e.label#h(.4em)]}else{[]})+e.body+
      (if p(en){text(font:latin-serif,lang:"en",[(#en)])}else{[]})))
    })
   }
  }
 }
}
