#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "chicago-notes-bibliography")
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let ok(t)=t!=none and t!="" and t!=[]
 let e=a.filter(x=>ok(x.at("name_en",default:none)))
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let en-units=e.map(x=>x.affiliation_list.map(y=>y.at("name_en",default:none))).flatten().filter(ok).dedup()
 let field(k,t)=if ok(t){par([#strong(k)#t])}
 let title(t,sz,face,above:0pt,below:0pt,weight:"regular")={
  set par(first-line-indent:0pt,justify:false,leading:14pt,spacing:14pt)
  block(width:100%,sticky:true,above:above,below:below,
   align(center,text(font:face,size:sz,top-edge:sz,bottom-edge:0pt,weight:weight,t)))
 }
 let targets=slots.bib_entries.map(x=>x.target).filter(ok).map(label)
 set document(title:meta.title,author:a.map(x=>x.name))
 set page(paper:"a4",margin:(x:90pt,y:72pt),header:counter(footnote).update(0),footer:none,numbering:none)
 set text(font:(latin-serif,zh-serif).flatten(),lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
 set par(leading:20.85pt,spacing:20.85pt,first-line-indent:(amount:24pt,all:true),justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:27%,stroke:.45pt),clearance:8pt,gap:6pt,indent:0pt)
 show footnote.entry:set text(font:(latin-serif,zh-serif).flatten(),size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(leading:7pt,spacing:7pt,first-line-indent:0pt)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 set heading(numbering:(..p)=>numbering(("一、","（一）","1.","（1）").at(calc.min(p.pos().len()-1,3)),p.pos().last()))
 show heading:hd=>block(width:100%,sticky:true,above:13pt,below:13pt,text(font:if hd.level==1{zh-sans}else{zh-serif},size:12pt,weight:"bold",hd))
 show quote.where(block:true):q=>block(width:100%,inset:(left:24pt,right:24pt),q.body)
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set par(leading:8pt,spacing:8pt,first-line-indent:0pt)
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:t=>{
  let h=t.children.at(0,default:none)
  if h!=none and h.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..h.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 v(7.6pt)
 title(meta.title,16pt,zh-sans)
 if ok(f("subtitle")){title(f("subtitle"),13pt,zh-sans,above:11pt)}
 if a.len()>0{
  let bio=if ok(f("bio")){f("bio")}else{
   let names(x)=x.affiliation_list.map(y=>y.name).filter(ok)
   let u=a.map(names).flatten().dedup()
   let groups=u.map(y=>[#a.filter(x=>y in names(x)).map(x=>x.name).join("、")，#y])
   let unattached=a.filter(x=>names(x).len()==0).map(x=>x.name).join("、")
   (groups+if ok(unattached){(unattached,)}else{()}).join("；")
  }
  let note=(("",bio),("基金项目：",f("funding")),("致谢：",s("acknowledgements")))
    .filter(row=>ok(row.last())).map(row=>[#strong(row.first())#row.last()]).join(linebreak())
  title([#a.map(x=>x.name).join("　")#footnote(numbering:"1",note)],12pt,(latin-serif,zh-serif).flatten(),above:26.2pt,below:45.5pt)
  counter(footnote).update(0)
 }else{v(17pt)}
 if ok(s("abstract")) or meta.keywords_list.len()>0 or ok(f("clc")) or ok(f("doc_code")) or ok(f("article_code")){
  set par(leading:21.05pt,spacing:21.05pt)
  field([摘#h(.7em)要：],s("abstract"))
  if meta.keywords_list.len()>0{field("关键词：",meta.keywords_list.join("；"))}
  let categories=(("中图分类号：",f("clc")),("文献标识码：",f("doc_code")),("文章编号：",f("article_code")))
    .filter(row=>ok(row.last())).map(row=>[#strong(row.first())#row.last()])
  if categories.len()>0{par(categories.join(h(1em)))}
  v(11pt)
 }
 slots.body
 let render-appendix(doc) = {
   counter(heading).update(0)
   set heading(supplement: [附录], numbering: (..args) => {
     let ns = args.pos()
     if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
     else { numbering("A.1", ..ns) }
   })
   let nodes = doc.fields().at("children", default: (doc,))
   let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
   let part(content, letter) = {
     for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
     counter(math.equation).update(0)
     let num(n) = letter + str(n)
     show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
     set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
     content
   }
   if cuts.len() == 0 {
     heading(numbering: none)[附录 A]
     counter(heading).update((1,))
     part(doc, "A")
   } else {
     for (i, start) in cuts.enumerate() {
       let stop = cuts.at(i + 1, default: nodes.len())
       nodes.at(start)
       let prefix = if i == 0 { nodes.slice(0, start) } else { () }
       part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
     }
   }
 }
 if ok(s("appendix")){ render-appendix(s("appendix")) }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.bibliography
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    block(width:100%,above:5pt,below:5pt,text(style:"italic",
      if meta.at("lang",default:"zh-CN") in ("zh-TW","zh-HK","zh-Hant") { [本刊採用隨文註釋，不列文末參考文獻表。手錄書目仍保留在原稿，請將相關條目移入相應註釋。] }
      else if meta.at("lang_code",default:"zh")=="zh" { [本刊采用随文注释，不列文末参考文献表。手录书目仍保留在原稿，请将相关条目移入相应注释。] }
      else { [This journal uses notes rather than an end-of-text reference list. Your manually entered references remain in the manuscript; move the relevant entries into the corresponding notes before submission.] }
    ))
  }
 let english={
  set text(font:latin-serif,lang:"en")
  if ok(f("title_en")){title(f("title_en"),16pt,zh-sans)}
  if e.len()>0{title(e.map(x=>x.name_en).join(", "),12pt,latin-serif,above:27pt)}
  if en-units.len()>0{title([(#en-units.join("; "))],12pt,latin-serif,above:21.05pt)}
  let en-abs=s("abstract-en")
  if ok(en-abs){v(17pt);field("Abstract: ",en-abs)}
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
 if ok(english){
  context {
   let full=measure(block(width:415.3pt,english)).height
   block(width:100%,above:30pt,breakable:full > 667pt,english)
  }
 }
}
