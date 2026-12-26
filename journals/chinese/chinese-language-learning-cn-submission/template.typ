#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let ok(x)=x!=none and x!="" and x!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let cn(a)=a.affiliation_list.map(u=>u.name).filter(ok).dedup()
 let rows=a.map(x=>x.affiliation_list).flatten().filter(x=>ok(x.name))
 let units=rows.map(x=>x.name).dedup()
 let en=a.filter(x=>ok(x.at("name_en",default:none)))
 let erows=en.map(x=>x.affiliation_list).flatten().filter(x=>ok(x.name) and ok(x.at("name_en",default:none)))
 let eunits=erows.map(x=>x.name).dedup()
 let names(w,eng:false)=w.map(x=>{
  let indices=cn(x).filter(y=>not eng or y in eunits).map(y=>units.position(z=>z==y)+1)
  let name=if eng{x.name_en}else{x.name}
  [#name#if units.len()>1 and indices.len()>0{super(indices.map(str).join(","))}]
 })
 let affiliation(name,english:false)={
  let k=units.position(x=>x==name)+1
  let n=if english{erows.find(x=>x.name==name).name_en}else{name}
  [#if units.len()>1{[#super(str(k))#h(.3em)]}#n]
 }
 let centerline(t,sz,face,above:0pt,below:0pt,bold:false)={
  set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt,justify:false)
  block(width:100%,sticky:true,above:above,below:below,align(center,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"},t)))
 }
 let c1=counter("hyl-main")
 let c2=counter("hyl-sub")
 let c3=counter("hyl-third")
 let c4=counter("hyl-fourth")
 let ex=counter("hyl-example")
 let lab(v)=text(font:zh-sans,weight:"bold",v)
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(width:188mm,height:260mm,margin:(x:58pt,y:57pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt,justify:true)
 set footnote(numbering:"(1)")
 set footnote.entry(separator:line(length:35%,stroke:.35pt),clearance:7pt,gap:4pt,indent:0pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:9pt,leading:4.1pt,spacing:4.1pt)
 show heading:hd=>{
  let intro=hd.level==1 and hd.body.func()==text and hd.body.text in ("引言","绪论","绪言")
  if hd.level==1{
   if not intro{c1.step()}
   c2.update(0);c3.update(0);c4.update(0)
   context centerline([#if intro{[零、]}else{c1.display("一、")}#hd.body],10.5pt,zh-sans,above:13pt,below:5.1pt,bold:true)
  }else{
   if hd.level==2{c2.step();c3.update(0);c4.update(0)}
   if hd.level==3{c3.step();c4.update(0)}
   if hd.level>=4{c4.step()}
   context block(width:100%,sticky:true,above:5.1pt,below:5.1pt,[
    #set par(first-line-indent:0pt,justify:false)
    #h(21pt)#if hd.level==2{c2.display("（一）")}else if hd.level==3{c3.display("1.")}else{c4.display("（1）")}
    #h(.35em)#hd.body
   ])
  }
 }
 show quote.where(block:true):q=>{
  ex.step()
  context {
   set par(first-line-indent:0pt,hanging-indent:16pt)
   block(width:100%,above:5.1pt,below:5.1pt,inset:(left:21pt),par([#ex.display("①")#h(.5em)#q.body]))
  }
 }
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(.6em)])
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt)
 set table(stroke:none,inset:(x:3pt,y:3pt))
 show table.cell:set par(first-line-indent:0pt,leading:4.1pt,spacing:4.1pt)
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.6pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.6pt))
  }else{t}
 }
 let f=if meta.is_blind{[]}else{
  (("[基金项目]",m("funding")),("[作者简介]",m("bio")),("",s("acknowledgements"))).filter(p=>ok(p.last())).map(p=>[#lab(p.first())#p.last()]).join(linebreak())
 }
 v(43pt)
 centerline([#meta.title#if ok(f){footnote(numbering:"①",f)}],22pt,zh-serif,below:13pt,bold:true)
 if ok(f){counter(footnote).update(0)}
 if a.len()>0{centerline(names(a).join("　"),15pt,zh-kai,below:12pt)}
 if units.len()>0{centerline([（#units.map(x=>affiliation(x)).join("；")）],9pt,zh-serif,below:17pt)}
 if ok(s("abstract")) or meta.keywords_list.len()>0{
  block(width:100%,inset:(x:21pt),above:4pt,below:14pt,{
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   set par(first-line-indent:(amount:18pt,all:true),leading:6.6pt,spacing:6.6pt)
   if ok(s("abstract")){par([#lab([\[摘#h(.8em)要\]])#s("abstract")])}
   if meta.keywords_list.len()>0{par([#lab([\[关键词\]])#meta.keywords_list.join("；")])}
  })
 }
 let codes=(("中图分类号",m("clc")),("文献标识码",m("doc_code")),("文章编号",m("article_code"))).filter(x=>ok(x.last()))
 if codes.len()>0{
  set par(first-line-indent:0pt)
  block(width:100%,inset:(left:34pt),text(size:9pt,codes.map(x=>[#lab([\[#x.first()\]])#h(.45em)#x.last()]).join(h(1.2em))))
 }
 slots.body
 if ok(s("appendix")){centerline([附录],10.5pt,zh-sans,above:9pt,below:5.1pt,bold:true);s("appendix")}
 if not meta.is_blind and ok(m("advisor_review")){par([#lab([导师评语：])#m("advisor_review")])}
 if slots.at("bibliography",default:none) not in (none,[]){
  block(width:100%,sticky:true,above:8pt,below:4pt,{
   set par(first-line-indent:0pt)
   lab([参考文献：])
  })
  {
   set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
   {set par(first-line-indent:0pt,hanging-indent:18pt,leading:6.6pt,spacing:6.6pt);slots.at("bib_manual", default: none)}
   if slots.at("bib_entries",default:()).any(e=>e.label!=none){
     oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:6.6pt,entry-spacing:6.6pt)
   }else{
     let b=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
     let renumbered=b.enumerate().map(((j,e))=>e+(label:[\[#(j+1)\]],))
     oni-bib-default(mode:"hanging",entries:renumbered,hanging-indent:18pt,leading:6.6pt,entry-spacing:6.6pt)
    }
   }
 }
 let eng={
  if ok(m("title_en")){centerline(m("title_en"),16pt,latin-serif,below:6pt,bold:true)}
  if en.len()>0{centerline(names(en,eng:true).join(" & "),12pt,latin-serif,below:4pt)}
  if eunits.len()>0{centerline(emph([(#eunits.map(x=>affiliation(x,english:true)).join("; "))]),10.5pt,latin-serif,below:6pt)}
  set text(font:latin-serif,lang:"en",size:10.5pt)
  set par(first-line-indent:0pt)
  if ok(s("abstract-en")){par([#strong[Abstract:] #s("abstract-en")])}
  if meta.keywords_en_list.len()>0{par([#strong[Key words:] #meta.keywords_en_list.join("; ")])}
 }
 if ok(eng){context block(width:100%,above:15pt,breakable:measure(block(width:416pt,eng)).height>590pt,eng)}
}
