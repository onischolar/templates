#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    let caps=block(width:100%,sticky:p.above,above:if p.above{0pt}else{4pt},below:if p.above{5pt}else{0pt},{
      set text(font:zh-strong,size:10.5pt,weight:"bold")
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
      align(center,p.captions)
    })
    let note=if p.note!=none{block(width:100%,above:3pt,below:3pt,{
      set text(font:zh-serif,size:7.5pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:false)
      align(left,p.note)
    })}
    if p.above{caps;p.body;note}
    else{p.body;caps;note}
    p.footnotes
  })
  let has(v)=v not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let f(k)=meta.at(k,default:"")
  let people=if meta.is_blind{()}else{meta.authors}
  let all=people.map(a=>a.affiliation_list).flatten()
  let names=all.map(a=>a.name).filter(has).dedup()
  let idx(u)=numbering(if f("unit_marking")=="letter"{"a"}else{"1"},names.position(x=>x==u)+1)
  let enunit(u)=all.find(x=>x.name==u and has(x.at("name_en",default:"")))
  let authorline(en:false)=people.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    let ns=a.affiliation_list.map(x=>x.name).filter(x=>x in names and (not en or enunit(x)!=none)).dedup().map(idx)
    if has(n){[#n#if names.len()>1 and ns.len()>0{super(ns.join(","))}]}
  }).filter(has).join(if en{", "}else{"，"})
  let unitline(en:false)=names.filter(x=>not en or enunit(x)!=none).map(x=>[#if names.len()>1{[#idx(x). ]}#if en{enunit(x).name_en}else{x}])
  let mail=people.filter(a=>a.at("corresponding",default:false)).map(a=>a.at("email",default:"")).filter(has).dedup()
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  let row(c,size:9pt,font:zh-serif,bold:false,a:left,sticky:false,space:5.25pt)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(font:font,size:size,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:a==left and not bold)
      align(a,c)
    })
  }
  row(meta.title,size:20pt,font:zh-serif,bold:true,a:center,sticky:true,space:10pt)
  if has(f("subtitle")){row([——#f("subtitle")],size:15pt,a:center,sticky:true)}
  row(authorline(),size:12pt,font:zh-serif,a:center,sticky:names.len()>0)
  let u=unitline()
  if u.len()>0{
    let parent=if f("unit_marking")=="letter" and has(f("common_institution")){[ #f("common_institution") ]}
    row([（#parent#u.join("；")）],size:10.5pt,a:center,sticky:true)
  }
  if has(s("abstract")){
    row([#text(font:zh-strong,weight:"bold")[提　要：]#s("abstract")],size:10.5pt)
  }
  if meta.keywords_list.len()>0{
    row([#text(font:zh-strong,weight:"bold")[关键词：]#meta.keywords_list.join("；")],size:10.5pt)
  }
  if has(f("clc")) or has(f("document_code")){
    row([#if has(f("clc")){[#strong[中图分类号：]#f("clc")]}#if has(f("document_code")){[　#strong[文献标识码：]#f("document_code")]}],size:10.5pt)
  }
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{numbering("一、",n.last())}
    else if n.len()==2{numbering("（一）",n.last())}
    else if n.len()==3{numbering("1.",n.last())}
    else if n.len()==4{numbering("（1）",n.last())}
    else if n.len()==5{numbering("1)",n.last())}
    else{numbering("1.1",..n)}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:10.5pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,size:10.5pt,weight:"bold")
  show heading.where(level:2):set text(font:zh-serif,size:10.5pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:it=>block(width:100%,above:6pt,below:6pt,sticky:true,[#if it.numbering!=none{counter(heading).display(it.numbering);h(.7em)}#it.body])

  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure.caption(separator:h(.5em))
  set table(align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  let note-count=counter("gansu-social-endnote")
  let note-label(n)=label("gansu-social-endnote-"+str(n))
  let marker(n)=numbering("①",n)
  let note-render(f)={
    note-count.step()
    context{
      let n=note-count.get().first()
      super(link(note-label(n),marker(n)))
      [#metadata((number:n,body:f.body)) <gansu-social-endnote-data>]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.has("children"){c.children.any(has-note)}
    else if c.has("body"){has-note(c.body)}
    else{false}
  }
  let endnoted(c)={
    if c.func()==footnote{note-render(c)}
    else if c.func()==[].func(){c.children.map(endnoted).join()}
    else if not has-note(c){c}
    else if c.func()==par{par(endnoted(c.body))}
    else if c.func()==strong{strong(endnoted(c.body))}
    else if c.func()==emph{emph(endnoted(c.body))}
    else if c.func()==link{link(c.dest,endnoted(c.body))}
    else if c.func()==quote{quote(block:c.block,endnoted(c.body))}
    else if c.func()==list{list(..c.children.map(endnoted),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(endnoted),tight:c.tight)}
    else if c.func()==list.item{list.item(endnoted(c.body))}
    else if c.func()==enum.item{
      if c.at("number",default:none)==none{enum.item(endnoted(c.body))}
      else{enum.item(c.number,endnoted(c.body))}
    }else{c}
  }
  {
    show footnote:note-render
    show table.cell:c=>if has-note(c.body){endnoted(c.body)}else{c}
    if has(s("body")){endnoted(s("body"))}
    let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
      counter(heading).update(0)
      set heading(supplement: lab, numbering: (..args) => {
        let ns = args.pos()
        if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
        else { numbering("A.1", ..ns) }
      })
      show heading.where(level: 1): h => if heading-style == none { h } else { context {
        let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
        heading-style(if n == [] { h.body } else { [#n #h.body] })
      }}
      let nodes = doc.fields().at("children", default: (doc,))
      let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
      let part(content, letter) = {
        for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
        counter(math.equation).update(0)
        let num(n) = letter + str(n)
        show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
        show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
        flow(content)
      }
      if cuts.len() == 0 {
        heading(numbering: none)[#lab A]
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
    if has(s("appendix")){
      render-appendix(s("appendix"),flow:endnoted)
    }
    if not meta.is_blind and has(s("acknowledgements")){row([#strong[致谢：]#endnoted(s("acknowledgements"))],size:10.5pt,font:zh-kai)}
  }
  context {
    let notes=query(<gansu-social-endnote-data>)
    if notes.len()>0{
      row([注释：],font:zh-strong,bold:true,size:10.5pt,sticky:true)
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5.25pt,spacing:5.25pt)
      for note in notes{
        let n=note.value.number
        [#metadata(none)#note-label(n)#link(note.location(),marker(n)) #note.value.body]
        parbreak()
      }
    }
  }
  if has(s("bibliography")){
    row([参考文献：],font:zh-strong,bold:true,size:10.5pt,sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:2em)
  }
  if not meta.is_blind{
    if has(f("funding")){
      row([#strong[基金项目：]#f("funding")],size:10.5pt)
    }
    if has(f("author_bio")){
      row([#strong[作者简介：]#f("author_bio")],size:10.5pt)
    }
    let contact=(f("correspondence"),f("contact"),mail.join("；")).filter(has).join("；")
    if has(contact){row([#strong[联系方式：]#contact],size:10.5pt)}
  }
  row(f("title_en"),font:latin-serif,size:14pt,bold:true,a:center,sticky:true)
  if has(f("subtitle_en")){row([— #f("subtitle_en")],font:latin-serif,size:12pt,a:center,sticky:true)}
  row(authorline(en:true),font:latin-serif,size:11pt,a:center,sticky:true)
  let eu=unitline(en:true)
  if eu.len()>0{row([(#eu.join("; "))],font:latin-serif,size:10.5pt,a:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif,size:10.5pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif,size:10.5pt)}
}
