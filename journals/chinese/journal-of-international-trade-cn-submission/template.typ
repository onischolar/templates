#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(k)=s(k) not in (none,[])
  let authors=if meta.is_blind{()}else{meta.authors}
  let size=10.5pt
  let pitch=18.25pt
  let lead=pitch - size
  let track=(157mm / 36) - size
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(top:30mm,bottom:22mm,inside:26.5mm,outside:26.5mm),binding:left,numbering:"1")
  set text(font:zh-serif,size:size,lang:"zh",top-edge:size,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let centered(c,font:zh-serif,size:12pt,weight:"regular",gap:lead)=block(width:100%,above:gap,below:gap,align(center,{
    set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt,tracking:0pt)
    set par(first-line-indent:0pt,leading:calc.max(4pt,pitch - size),spacing:lead)
    c
  }))
  let title(c)=centered(c,font:zh-sans,size:22pt,weight:"bold",gap:pitch)
  let heading-no(..n)={
    let p=n.pos()
    let i=p.last()
    if p.len()==1{[#numbering("一",i)、]}
    else if p.len()==2{[（#numbering("一",i)）]}
    else if p.len()==3{[#i. ]}
    else{[（#i）]}
  }
  set heading(numbering:heading-no)
  show heading:h=>context{
    let n=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if h.level==1{pitch}else{lead},below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      set text(font:if h.level==2{zh-kai}else{zh-serif},size:if h.level==1{12pt}else{size},tracking:0pt)
      align(if h.level==1{center}else{left},pad(left:if h.level==1{0pt}else{2em},[#n#h.body]))
    })
  }
  set footnote.entry(separator:line(length:25%,stroke:.4pt),gap:3pt,clearance:10pt)
  show footnote.entry:set text(font:zh-serif,size:9pt,tracking:0pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  let field(label,content)=if content not in ("",none,[]){
    block(width:100%,above:lead,below:lead,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead)
      [#strong(label)#content]
    })
  }
  let info=(has("abstract") or has("abstract-en") or meta.keywords_list.len()>0 or meta.keywords_en_list.len()>0 or
    g("title_en")!="" or g("classification")!="" or authors.len()>0 or
    (not meta.is_blind and (g("funding")!="" or g("author_bio")!="" or g("contact")!="")))
  if info{
    title(meta.title)
    if authors.len()>0{
      centered(authors.map(a=>a.name).join(h(1.2em)),font:zh-kai,size:12pt)
    }
    field([摘要：],s("abstract"))
    field([关键词：],meta.keywords_list.join("；"))
    field([中图分类号：],g("classification"))
    if g("title_en")!=""{centered(g("title_en"),font:latin-sans,size:14pt,weight:"bold",gap:pitch)}
    if authors.any(oni-a => oni-a.at("name_en", default: "") not in (none, "")){centered(authors.map(oni-a => oni-a.at("name_en", default: "")).filter(oni-name => oni-name not in (none, "")).join(h(1.2em)),font:latin-serif,size:11pt)}
    if has("abstract-en"){field([Abstract: ],s("abstract-en"))}
    field([Keywords: ],meta.keywords_en_list.join("; "))
    if not meta.is_blind{
      field([基金项目：],g("funding"))
      if authors.len()>0{
        field([作者信息：],authors.map(a=>[
          #a.name#if a.affiliation_list.len()>0{[：#a.affiliation_list.map(u=>u.name).dedup().join("；")]}
          #if a.at("email",default:"") not in ("",none){[，电子邮箱：#a.email]}
        ]).join([；]))
      }
      field([作者简介：],g("author_bio"))
      field([联系方式：],g("contact"))
      if has("acknowledgements"){field([致谢：],s("acknowledgements"))}
    }
    pagebreak(weak:true)
  }
  title(meta.title)
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(1em))
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:pitch,below:pitch)
  show figure:f=>{
    show block.where(above:.35em):set block(width:100%)
    f
  }
  show figure.caption:set text(size:9pt,tracking:0pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(stroke:(top:.35pt,bottom:.35pt,left:none,right:none))
  show table.cell:set text(size:9pt,tracking:0pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  {
    set text(tracking:track)
    show regex("[\\p{Latin}\\p{N}]+(?:[\\p{Zs}’'._-][\\p{Latin}\\p{N}]+)*"): set text(tracking:0pt)
    s("body")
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
    if has("appendix"){ render-appendix(s("appendix")) }
  }
  if has("bibliography"){
    block(width:100%,sticky:true,above:pitch,below:lead,align(center,text(size:10.5pt,weight:"bold")[[参考文献]]))
    render-bib(s("bibliography"),size:9pt,leading:4pt,hanging-indent:2em)
  }
}
