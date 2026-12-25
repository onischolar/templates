#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "chicago-notes-bibliography")
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show: oni-academic-defaults
 let a=if meta.is_blind{()}else{meta.authors}
 let e=a.filter(x=>x.at("name_en",default:none)!=none and x.at("name_en",default:"")!="")
 let f(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let ok(v)=v!=none and v!="" and v!=[]
 let field(k,x)=if ok(x){par([#strong(k)#x])}
 let targets=slots.bib_entries.map(x=>x.target).filter(ok).map(label)
 let blocks=slots.body.fields().at("children",default:())
 let first=blocks.find(x=>x.func()==heading)
 let intro(v)=v in ([引言],[引 言],[引　言])
 let off=if first!=none and intro(first.body){1}else{0}
 let title(v,size,face,above:0pt,below:0pt,leading:7pt)={
  set par(first-line-indent:0pt,justify:false,leading:leading,spacing:leading)
  block(width:100%,sticky:true,above:above,below:below,
    align(center,text(font:face,weight:"bold",size:size,top-edge:size,bottom-edge:0pt,v)))
 }
 set page(width:612.28pt,height:824.88pt,margin:(x:75.1pt,top:106.2pt,bottom:76.8pt),
   header:counter(footnote).update(0),footer:none,numbering:none)
 set document(title:meta.title,author:a.map(x=>x.name))
 set text(font:(latin-serif,zh-serif).flatten(),lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(leading:5.25pt,spacing:5.25pt,first-line-indent:(amount:2em,all:true),justify:true)
 set footnote(numbering:"①")
 set footnote.entry(separator:line(length:27%,stroke:.45pt),clearance:7pt,gap:3pt,indent:16pt)
 show footnote.entry:set text(font:(latin-serif,zh-serif).flatten(),size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
 show link:l=>if not other-style and (l.dest in targets) {l.body}else{l}
 set heading(numbering:(..seq)=>{
  let p=seq.pos(); let n=if p.len()==1{p.first()-off}else{p.last()}
  if n<=0{[]}else{numbering(("一、","（一）","1.","（1）").at(calc.min(3,p.len()-1)),n)}
 })
 show heading:it=>context{
  let p=counter(heading).get()
  let content=if p== (1,) and off==1{[引#h(1em)言]}else{[#if it.numbering!=none{counter(heading).display(it.numbering)}#it.body]}
  let face=if it.level==1{zh-sans}else if it.level==2{zh-kai}else{zh-serif}
  block(width:100%,sticky:true,above:5.25pt,below:5.25pt,inset:(left:21pt),
    text(font:face,weight:if it.level==1{"bold"}else{"regular"},content))
 }
 show quote.where(block:true):q=>block(width:100%,inset:(left:2em,right:2em),q.body)
 set math.equation(numbering:"(1)")
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:[#h(1em)])
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
 show figure.caption.where(position:top):c=>block(sticky:true,c)
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(x=>x.func() in (table.hline,table.vline)){
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 v(50.4pt)
 title(meta.title,20pt,zh-serif,below:0pt)
 if ok(f("subtitle")){title(f("subtitle"),14pt,zh-serif,above:9pt)}
 if a.len()>0{
  let bios=a.map(x=>{
   let u=x.affiliation_list.map(y=>y.name).filter(ok).dedup().join("、")
   [#x.name#if ok(u){[，#u]}]
  }).join("；")
  let bio=if ok(f("bio")){f("bio")}else{bios}
  let note=(("作者简介：",bio),("基金项目：",f("funding")),("致谢：",s("acknowledgements")))
    .filter(x=>ok(x.last())).map(x=>[#if x.first()=="作者简介："{text(font:zh-kai,x.first())}else{x.first()}#x.last()]).join(linebreak())
  let people=a.map(x=>if x.name.matches(regex("^[一-龥]{2}$")).len()>0{x.name.clusters().join("　")}else{x.name}).join("　")
  align(center,block(width:100%,sticky:true,above:36pt,below:32.5pt,
    text(font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt,
     [#people#footnote(numbering:n=>[],note)])))
  counter(footnote).update(0)
 }
 if ok(s("abstract")) or meta.keywords_list.len()>0{
  block(width:100%,inset:(x:22.7pt),below:15.75pt)[
   #set text(font:zh-kai)
   #field(text(font:zh-sans)[摘#h(1em)要：],s("abstract"))
   #if meta.keywords_list.len()>0{field(text(font:zh-sans)[关键词：],meta.keywords_list.join("；"))}
  ]
 }
 slots.body
 if ok(s("appendix")){heading(numbering:none)[附录];s("appendix")}
  if other-style and slots.bib_entries.len() > 0 {
    parbreak()
    slots.bibliography
  }
 {
  set text(font:latin-serif,lang:"en")
  if ok(f("title_en")){title(f("title_en"),14pt,latin-serif,above:20pt,below:12pt,leading:13.5pt)}
  if e.len()>0{block(width:100%,sticky:true,above:9pt,below:14pt,align(center,emph(e.map(x=>x.name_en).join(", "))))}
  field("Abstract: ",s("abstract-en"))
  if meta.keywords_en_list.len()>0{field("Keywords: ",meta.keywords_en_list.join("; "))}
 }
}
