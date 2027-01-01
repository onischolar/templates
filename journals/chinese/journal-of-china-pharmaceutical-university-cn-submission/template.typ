#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let p(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let raw=au.map(a=>a.at("affiliation_list",default:())).flatten()
  let units=raw.map(x=>x.name).filter(has).dedup()
  let unit-en(x)={
    let u=raw.find(y=>y.name==x and has(y.at("name_en",default:"")))
    if u!=none{u.name_en}
  }
  let author-label(a,en:false)={
    let name=if en{a.at("name_en",default:"")}else{a.name}
    let nums=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u in units).dedup().map(u=>str(units.position(x=>x==u)+1))
    [#name#if units.len()>1 and nums.len()>0{super(nums.join(","))}#if a.at("corresponding",default:false){super("*")}]
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:8.7pt,spacing:8.7pt,justify:true)
  let line(c,size:12pt,font:zh-serif,weight:"regular",at:left,pitch:20.7pt,after:6pt)=block(width:100%,above:0pt,below:after,{
    set text(font:font,size:size,weight:weight,top-edge:1em,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:pitch - size,spacing:pitch - size,justify:at==left)
    align(at,c)
  })
  line(meta.title,size:18pt,font:zh-strong,weight:"bold",at:center,pitch:24pt,after:8pt)
  if named {
    let notes=()
    let correspondents=au.filter(a=>a.at("corresponding",default:false))
    if correspondents.len()==0 {
      let first=au.find(a=>has(a.at("email",default:"")))
      if first!=none{correspondents=(first,)}
    }
    let emails=correspondents.map(a=>a.at("email",default:"")).filter(has).dedup()
    let contact=if has(p("corresponding_info")){p("corresponding_info")}else{emails.join("；")}
    if has(contact){notes.push([\*通信作者 E-mail：#contact])}
    if has(p("funding")){notes.push([基金项目：#p("funding")])}
    if au.len()>0 or notes.len()>0{
      line([#au.map(a=>author-label(a)).join("，")#if notes.len()>0{footnote(numbering:_=>[],notes.join(linebreak()))}],size:12pt,at:center,pitch:20.7pt,after:6pt)
      if notes.len()>0{counter(footnote).update(0)}
    }
  }
  for (i,u) in units.enumerate(){line([#if units.len()>1{[#(i+1). ]}#u],size:10.5pt,at:center,pitch:15pt)}
  v(6pt)
  if has(s("abstract")){line([#strong[摘要：]#s("abstract")],pitch:20.7pt)}
  if meta.keywords_list.len()>0{line([#strong[关键词：]#meta.keywords_list.join("；")])}
  
  if has(p("title_en")){v(8pt);line(p("title_en"),size:14pt,font:latin-serif,at:left,pitch:19pt,after:4pt)}
  let en-au=au.filter(a=>has(a.at("name_en",default:"")))
  if en-au.len()>0{line(en-au.map(a=>author-label(a,en:true)).join(", "),font:latin-serif,at:left)}
  for (i,u) in units.enumerate(){if has(unit-en(u)){line([#if units.len()>1{[#(i+1). ]}#unit-en(u)],size:10.5pt,font:latin-serif,at:left,pitch:15pt)}}
  if has(s("abstract-en")){line([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{line([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  if named and has(p("funding_en")){line(p("funding_en"),font:latin-serif,size:10.5pt,pitch:15pt)}
  v(12pt)
  set heading(numbering:"1.1.1")
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1")
  show figure:set block(above:5.5pt,below:5.5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  // The journal uses English caption labels and Chinese references in the prose.
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table){
      let n=numbering(e.numbering,..counter(figure.where(kind:e.kind)).at(e.location()))
      link(e.location(),if e.kind==table {[表#n]}else{[图#n]})
    }else{r}
  }
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:latin-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.kind==table,align(center,c))
  show table.cell:set text(font:latin-serif,size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  s("body")
  if named and has(s("acknowledgements")){heading(numbering:none)[致谢];s("acknowledgements")}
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
  if has(s("appendix")){ render-appendix(s("appendix")) }
  if has(s("bibliography")){
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:5pt,entry-spacing:5pt)
  }
}
