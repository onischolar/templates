#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let named=not meta.is_blind
 let a=if named{meta.authors}else{()}
 let p(x)=x!=none and x!="" and x!=[]
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let font=zh-serif
 let body=10.3pt
 let lead=5.42pt
 let center-line(x,face:font,size:body,weight:"regular",above:0pt,below:6pt)=block(width:100%,sticky:true,above:above,below:below,{
  set par(first-line-indent:0pt,leading:5.55pt,spacing:5.55pt,justify:false)
  align(center,text(font:face,size:size,top-edge:size,bottom-edge:0pt,weight:weight,x))
 })
 let head(name,v,face:zh-sans)=if p(v){par([#text(font:face,weight:"bold",name)#v])}
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(left:66.5pt,right:66.5pt,top:88pt,bottom:63pt),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:font,lang:"zh",size:body,top-edge:body,bottom-edge:0pt)
 set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:36%,stroke:.4pt),clearance:7pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(font:font,size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt)
 let h1=counter("cess-1")
 let h2=counter("cess-2")
 let h3=counter("cess-3")
 let h4=counter("cess-4")
 show heading:it=>{
  if it.level==1{h1.step();h2.update(0);h3.update(0);h4.update(0)}
  else if it.level==2{h2.step();h3.update(0);h4.update(0)}
  else if it.level==3{h3.step();h4.update(0)}
  else{h4.step()}
  let t=context {
   let n=if it.level==1{h1.display("一、")}else if it.level==2{h2.display("（一）")}else if it.level==3{h3.display("1.")}else{h4.display("（1）")}
   [#n#h(.25em)#it.body]
  }
  if it.level==1{center-line(t,face:zh-serif,size:11.84pt,weight:"bold",above:13pt,below:9pt)}
  else{
   set par(first-line-indent:(amount:2em,all:true),justify:false)
   block(width:100%,sticky:true,above:5.4pt,below:5.4pt,text(font:if it.level==2{zh-kai}else{font},t))
  }
 }
 set math.equation(numbering:"（1）")
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.75em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:font,size:9pt,top-edge:9pt,bottom-edge:0pt,weight:"bold")
 show figure.caption:set par(first-line-indent:0pt,leading:4.7pt,spacing:4.7pt)
 set table(stroke:none,align:center,inset:(x:3.5pt,y:3pt))
 show table.cell:set text(size:8.8pt,top-edge:8.8pt,bottom-edge:0pt)
 show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(d=>d.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.7pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.7pt))
  }else{t}
 }
 v(54pt)
 center-line(meta.title,face:font,size:22.5pt,weight:"bold",below:28pt)
 if a.len()>0{center-line(a.map(v=>v.name).join("　"),face:zh-kai,size:13.68pt,below:18pt)}
 pad(x:21.4pt,{
  set text(font:zh-kai,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:18pt,all:true),leading:5.97pt,spacing:5.97pt)
  head("摘要：",s("abstract"))
  if meta.keywords_list.len()>0{head("关键词：",meta.keywords_list.join("；"))}
 })
 if named and p(f("funding")){
  footnote(numbering:_=>[],[#strong[基金项目：]#f("funding")])
  counter(footnote).update(0)
 }
 v(19pt)
 slots.body
 if p(s("appendix")){center-line([附录],size:11.84pt,weight:"bold",above:8pt);s("appendix")}
 if named and p(s("acknowledgements")){s("acknowledgements")}
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]){
  block(sticky:true,above:11pt,below:6pt,text(font:zh-sans,weight:"bold",[参考文献：]))
  set text(size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:5.97pt,spacing:5.97pt,justify:true)
    slots.at("bib_manual", default: none)
  let tr=if p(f("translated_keys")){f("translated_keys").split("\n")}else{()}
  let bib=slots.bib_entries
  let ordered=bib.filter(x=>x.lang=="zh" and x.key not in tr)+bib.filter(x=>x.key in tr)+bib.filter(x=>x.lang!="zh" and x.key not in tr)
  for e in ordered{block(width:100%,breakable:true,below:5.97pt,{
   if e.target!=none{[#metadata(none)#label(e.target)]}
   par(e.body)
  })}
 }
 if p(f("title_en")) or p(s("abstract-en")) or meta.keywords_en_list.len()>0{
  v(17pt)
  set text(lang:"en",font:latin-serif,size:8.83pt,top-edge:8.83pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.97pt,spacing:5.97pt)
  if p(f("title_en")){center-line(f("title_en"),face:latin-serif,size:13.8pt,weight:"bold",below:8pt)}
  let en=a.filter(x=>p(x.at("name_en",default:none)))
  if en.len()>0{center-line(en.map(x=>x.name_en).join(", "),face:latin-serif,size:9.5pt,below:9pt)}
  if p(s("abstract-en")){block(width:100%,sticky:meta.keywords_en_list.len()>0,breakable:true,below:5.97pt,head("Abstract: ",s("abstract-en"),face:latin-serif))}
  if meta.keywords_en_list.len()>0{head("Key words: ",meta.keywords_en_list.join("; "),face:latin-serif)}
 }
 if named{
  set text(size:7.76pt,top-edge:7.76pt,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5.3pt,spacing:5.3pt)
  v(12pt)
  if a.len()>0{
   let byperson=a.map(x=>{
    let u=x.affiliation_list.map(z=>z.name).filter(p).dedup()
    [#x.name#if u.len()>0{[（#u.join("；")）]}]
   })
   block(width:100%,breakable:true,sticky:p(f("bio")) or p(f("contact")),head("作者及供职单位：",byperson.join("；")))
  }
  if p(f("bio")){block(width:100%,breakable:true,sticky:p(f("contact")),head("作者简介：",f("bio")))}
  head("通信地址及联系方式：",f("contact"))
 }
}
