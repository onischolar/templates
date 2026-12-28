#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:26mm,y:25mm),numbering:"1")
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  if authors.len()>0{
    row([作者信息],fs:18pt,face:zh-strong,weight:"bold",where:center)
    row(meta.title,fs:14pt,where:center)
    if has(get("title_en")){row(get("title_en"),face:latin-serif,where:center)}
    for a in authors{
      row([姓名：#a.name #if has(a.at("name_en",default:"")){a.name_en}])
      let au=a.affiliation_list.map(u=>u.name).filter(has)
      if au.len()>0{row([单位：#au.join("；")])}
      if has(a.at("email",default:none)){row([邮箱：#a.email])}
    }
    if has(get("author_bio")){row([作者简介：#get("author_bio")])}
    if has(get("contact")){row([联系方式：#get("contact")])}
    if has(get("funding")){row([基金项目：#get("funding")])}
    pagebreak()
  }
  row(meta.title,fs:20pt,face:zh-strong,weight:"bold",where:center)
  if has(get("subtitle")){row([——#get("subtitle")],fs:16pt,where:center)}
  if has(slot("abstract")){row([#text(font:zh-strong,weight:"bold")[［摘要］]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#text(font:zh-strong,weight:"bold")[［关键词］]#meta.keywords_list.join("；")],fs:11pt)}
  if has(get("classification")){row([［中图分类号］#get("classification")],fs:10.5pt)}
  if has(get("title_en")){row(get("title_en"),fs:14pt,face:latin-serif,weight:"bold",where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Key words:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  let hnum(..ns)={
    let vals=ns.pos()
    if vals.len()==1{[#vals.first().]}else{vals.map(str).join(".")}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-strong,weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show heading:h=>align(left,h)
  let circle(n)=if n<=20{str.from-unicode(9311+n)}else if n<=35{str.from-unicode(12860+n)}else if n<=50{str.from-unicode(12941+n)}else{str(n)}
  let flatten-note(c)={
    if c.func()==footnote{flatten-note(c.body)}
    else if c.func()==[].func(){c.children.map(flatten-note).join()}
    else if c.func()==par{par(flatten-note(c.body))}
    else if c.func()==strong{strong(flatten-note(c.body))}
    else if c.func()==emph{emph(flatten-note(c.body))}
    else if c.func()==link{link(c.dest,flatten-note(c.body))}
    else{c}
  }
  let mark(f)={
    counter("sdwy-note").step()
    context{
      let n=counter("sdwy-note").get().first()
      [#super(link(label("sdwy-note-"+str(n)),circle(n)))#metadata((n:n,body:flatten-note(f.body)))<sdwy-note>]
    }
  }
  let has-note(c)={
    if c.func()==footnote{true}
    else if c.func()==[].func(){c.children.any(has-note)}
    else if c.func() in (list,enum){c.children.any(has-note)}
    else if c.func() in (par,quote,strong,emph,link,list.item,enum.item){has-note(c.body)}
    else{false}
  }
  let render-notes(c)={
    if c.func()==footnote{mark(c)}
    else if c.func()==[].func(){c.children.map(render-notes).join()}
    else if not has-note(c){c}
    else if c.func()==par{par(render-notes(c.body))}
    else if c.func()==quote{quote(block:c.block,render-notes(c.body))}
    else if c.func()==strong{strong(render-notes(c.body))}
    else if c.func()==emph{emph(render-notes(c.body))}
    else if c.func()==link{link(c.dest,render-notes(c.body))}
    else if c.func()==list.item{list.item(render-notes(c.body))}
    else if c.func()==enum.item{
      if c.fields().at("number",default:none)==none{enum.item(render-notes(c.body))}
      else{enum.item(c.number,render-notes(c.body))}
    }
    else if c.func()==list{list(..c.children.map(render-notes),tight:c.tight)}
    else if c.func()==enum{enum(..c.children.map(render-notes),tight:c.tight)}
    else{c}
  }
  set figure(numbering:"1",gap:5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(stroke:.4pt,align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  render-notes(slot("body"))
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
  if has(slot("appendix")){
    render-appendix(slot("appendix"),flow:render-notes)
  }
  if not meta.is_blind and has(slot("acknowledgements")){row([致谢：#slot("acknowledgements")],fs:11pt)}
  context{
    let notes=query(<sdwy-note>)
    if notes.len()>0{
      heading(numbering:none)[注释]
      set text(font:zh-serif,size:10.5pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:5pt,spacing:5pt)
      for e in notes{
        [#par([#circle(e.value.n) #e.value.body])#label("sdwy-note-"+str(e.value.n))]
      }
    }
  }
  if has(slot("bib_manual")) or has(slot("bibliography")){
    heading(numbering:none)[参考文献]
    if has(slot("bib_manual")) and slots.at("bib_entries",default:()).len()==0{slot("bib_manual")}
    else{render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
  }
}
