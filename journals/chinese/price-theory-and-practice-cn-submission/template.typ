#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let authors=if meta.is_blind {()}else{meta.authors}
 let groups=authors.map(a=>a.at("affiliation_list",default:())).flatten().map(u=>get(u,"name")).filter(has).dedup()
 let panel(c,s:12pt,f:zh-serif,w:"regular",centered:false,above:0pt,below:0pt,sticky:false)=block(width:100%,breakable:true,sticky:sticky,above:above,below:below,{
  set par(first-line-indent:0pt)
  set text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w)
  if centered {align(center,c)} else {c}
 })
 let row(label,x,s:10.5pt,f:zh-serif)=if has(x){panel([#label#x],s:s,f:f,below:4pt)}
 let fields=(
 ("author_biographies", [作者简介：]),("funding",[基金项目：]),("corresponding_email",[电子邮箱：]),
 ("phone",[手机号码：]),("correspondence_address",[通讯地址：]),("contact_postal_code",[邮政编码：])
 )
 show:oni-academic-defaults
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:26mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:24pt,all:true),justify:true,leading:6pt,spacing:6pt)
 let ns(..a)={
  let n=a.pos()
  if n.len()==1 {numbering("一、",n.last())}
  else if n.len()==2 {numbering("（一）",n.last())}
  else if n.len()==3 {numbering("1.",n.last())}
  else {numbering("（1）",n.last())}
 }
 set heading(numbering:ns)
 show heading:x=>context {
  let d=x.at("depth",default:1)
  panel([#if x.numbering!=none {counter(heading).display(x.numbering);h(.45em)}#x.body],s:if d==1 {14pt}else{12pt},f:if d<=2 {zh-sans}else{zh-serif},w:if d<=2 {"bold"}else{"regular"},above:8pt,below:5pt,sticky:true)
 }
 set table(stroke:(_,y)=>(top:if y==0{.9pt},bottom:if y==0{.5pt}),inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
 show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show figure.caption:set align(center)
 show figure.caption.where(position:top):set block(sticky:true)
 set math.equation(numbering:"(1)",number-align:end,supplement:[式])
 let title()=panel(meta.title,s:20pt,f:zh-sans,w:"bold",centered:true,below:13pt,sticky:true)
 if not meta.is_blind and (authors.len()>0 or fields.any(p=>has(val(p.first())))) {
  title()
  if authors.len()>0 {panel(authors.map(a=>a.name).join("，"),centered:true,below:7pt)}
  if groups.len()>0 {panel(groups.join("；"),centered:true,s:10.5pt,below:14pt)}
  for (k,l) in fields {row(l,val(k),s:12pt)}
  pagebreak(weak:true)
 }
 title()
 row([摘要：],slots.at("abstract",default:none),f:zh-kai)
 if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),f:zh-kai)}
 v(6pt)
 slots.body
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
  set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  panel([参考文献],s:12pt,f:zh-sans,w:"bold",above:9pt,below:5pt,sticky:true)
  ({render-bib(slots.at("bib_manual",default:none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}})
 }
 let et=val("title_en")
 let ae=slots.at("abstract-en",default:none)
 if has(et) or has(ae) or meta.keywords_en_list.len()>0 {
  set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt)
  if has(et) {panel(et,s:14pt,f:latin-serif,w:"bold",centered:true,above:10pt,below:5pt,sticky:true)}
  row([Abstract: ],ae,f:latin-serif)
  if meta.keywords_en_list.len()>0 {row([Keywords: ],meta.keywords_en_list.join("; "),f:latin-serif)}
 }
 if "appendix" in slots {render-appendix(slots.appendix)}
}
