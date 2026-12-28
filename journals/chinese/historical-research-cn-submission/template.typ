#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
  show:oni-academic-defaults
  set footnote(numbering: page-footnotes("①"))
  let authors=if meta.is_blind{()}else{meta.authors}
  let get(k)=meta.at(k,default:"")
  let fmt(x,s:12pt,f:zh-serif,w:"regular")=text(x,font:f,size:s,weight:w)
  let plain(x)=block(width:100%,{set par(first-line-indent:0pt);x})
  let cen(x)=align(center,plain(x))
  let width=143.5mm
  let names=authors.map(a=>a.name).join("　")
  let hasstar=not meta.is_blind and (get("funding")!="" or "acknowledgements" in slots)
  set document(title:meta.title,author:authors.map(a=>a.name))
  let running=context{
    let pg=counter(page).get().first()
    if pg>1 {cen(fmt(if calc.rem(pg,2)==0{[历　史　研　究]}else{meta.title},s:10.5pt));line(length:100%,stroke:.4pt)}
  }
  let folio=context align(if calc.rem(counter(page).get().first(),2)==0{left}else{right},fmt(counter(page).display(),s:10.5pt,f:latin-serif))
  set page(width:200mm,height:280mm,margin:(x:28.25mm,top:38mm,bottom:34mm),
    numbering:none,header:running,header-ascent:10mm,footer:folio,footer-descent:11mm)
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6.4pt,spacing:6.4pt)
  let hnum(..n)={
    let a=n.pos();let i=a.last()
    if a.len()==1{[#numbering("一",i)、]}else if a.len()==2{[（#numbering("一",i)）]}
    else if a.len()==3{[#i. ]}else{[（#i）]}
  }
  set heading(numbering:hnum)
  show heading:h=>context{
    let l=h.level
    let b=if h.numbering==none{[]}else{numbering(h.numbering,..counter(heading).at(h.location()))}
    block(width:100%,sticky:true,above:if l==1{24pt}else{6.4pt},below:if l==1{17pt}else{6.4pt},
      if l==1{cen(fmt([#b#h.body],s:16pt,f:zh-serif,w:"bold"))}
      else{plain(pad(left:2em,fmt([#b#h.body],f:if l==2{zh-kai}else{zh-serif})))})
  }
  let circ(n)=if n<=20{str.from-unicode(9311+n)}else{str(n)}
  set footnote.entry(gap:3pt,indent:1em,clearance:8pt,separator:line(length:100%,stroke:.4pt))
  let native=slots.bib_entries.filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if not other-style and (l.dest in native) {l.body}else{l}
  show footnote.entry:e=>context{
    let loc=e.note.location()
    let n=counter(footnote).at(loc).first()
    let mark=numbering(e.note.numbering,..counter(footnote).at(e.note.location()))
    set text(font:zh-kai+latin-serif,size:10.5pt)
    set par(first-line-indent:0pt,hanging-indent:1.6em,leading:4pt,spacing:4pt)
    pad(left:1em,block([#link(loc,numbering(e.note.numbering,..counter(footnote).at(e.note.location())))#h(.6em)#e.note.body]))
  }
  let flatten(b)={
    if b.func()==footnote{flatten(b.body)}
    else if b.func()==link and b.dest in native{flatten(b.body)}
    else if b.func()==[].func(){b.children.map(flatten).join()}
    else if b.func()==par{par(flatten(b.body))}
    else{b}
  }
  let notes(b)={
    if b.func()==footnote{footnote(flatten(b.body))}
    else if b.func()==[].func(){b.children.map(notes).join()}
    else if b.func()==par{par(notes(b.body))}
    else{b}
  }
  let note={
    if get("funding")!=""{get("funding")}
    if "acknowledgements" in slots{if get("funding")!=""{linebreak()};slots.acknowledgements}
  }
  line(length:100%,stroke:.4pt)
  v(35pt)
  cen([#fmt(meta.title,s:27.5pt,f:zh-serif,w:"bold")#if hasstar and get("subtitle")==""{footnote(numbering:_=>"*",note)}])
  if get("subtitle")!=""{
    v(8pt)
    cen([#fmt([——#get("subtitle")],s:16pt,f:zh-kai)#if hasstar{footnote(numbering:_=>"*",note)}])
  }
  if authors.len()>0{v(18pt);cen(fmt(names,s:14pt,f:zh-kai))}
  v(18pt)
  line(length:100%,stroke:.4pt)
  if "abstract" in slots or meta.keywords_list.len()>0{
    v(20pt)
    block(width:100%,inset:(x:4.5mm),{
      set text(font:zh-fangsong,size:12pt)
      set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt)
      if "abstract" in slots{[#fmt([摘　要：],f:zh-sans)#slots.abstract]}
      if meta.keywords_list.len()>0{par([#fmt([关键词：],f:zh-sans)#meta.keywords_list.join("　")])}
    })
  }
  v(22pt)
  context{
    // A three-line title and full abstract can consume the first page's note space.
    // Keep cited text and its notes on subsequent pages instead of stranding notes
    // on the title page when the first body paragraph is pushed forward.
    if "abstract" in slots and (measure(fmt(meta.title,s:27.5pt,f:zh-serif,w:"bold"),width:width).height > 65pt or here().position().y > 535pt){
      pagebreak(weak:true)
    }
  }
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.6em))
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set block(above:12pt,below:12pt)
  show figure.where(kind:image):f=>{
    show figure.caption:c=>cen(fmt(c,s:10.5pt,f:zh-serif,w:"regular"))
    f
  }
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>context{
    set table(align:left+top,inset:(x:3pt,y:3pt),stroke:(_,y)=>(bottom:if y==0{.5pt}else{none}))
    show table:set text(size:10.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    show figure.caption:c=>block(width:100%,sticky:true,above:0pt,below:0pt,
      cen(fmt(c,s:10.5pt,f:zh-serif,w:"regular")))
    let kids=f.body.at("children",default:())
    let t=if kids.len()>0 and kids.first().func()==table{kids.first()}else{none}
    if t!=none and f.caption!=none{
      let same=t.columns.all(x=>x==auto)
      let w=if same{width}else{measure(t,width:width).width}
      show table.cell:c=>context{
        let head=c.y==0
        let continued=head and here().page()>f.location().page()
        let no=numbering(f.numbering,..f.caption.counter.at(f.location()))
        let label=block(width:w,above:0pt,below:0pt,align(left,fmt([续表 #no],s:10.5pt,f:zh-serif,w:"regular")))
        let extra=if continued{measure(label,width:w).height+6pt}else{0pt}
        block(width:if same{w*c.colspan/t.columns.len()}else{auto},above:0pt,below:0pt,{
          if head and c.x==0{
            if continued{place(top+left,pdf.artifact(label))}
            place(top+left,dy:extra - 2pt,pdf.artifact(line(length:w,stroke:.5pt)))
          }
          if continued{v(extra,weak:false)}
          c
        })
      }
      block(above:12pt,below:12pt,breakable:true,f)
    }else{block(above:12pt,below:12pt,breakable:true,f)}
  }
  notes(slots.body)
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
  if "appendix" in slots{
    render-appendix(slots.appendix,heading-style:v=>cen(fmt(v,s:16pt,f:zh-serif,w:"bold")),flow:notes)
  }
  let manual-bib = slots.at("bib_manual", default:none)
  if other-style and (slots.bib_entries.len() > 0 or manual-bib not in (none, [], [ ], "")) {
    parbreak()
    slots.at("bibliography", default: none)
  } else if not other-style and manual-bib not in (none, [], [ ], "") {
    let bib-lang = meta.at("lang", default: "zh-CN")
    let review-note = if bib-lang in ("zh-TW", "zh-HK", "zh-Hant") { [手錄文獻只在完整核對稿中顯示，不屬於正式投稿正文；該刊依注釋體例排引文。] }
      else if bib-lang.starts-with("zh") { [手录文献只在完整核对稿中显示，不属于正式投稿正文；该刊依注释体例排引文。] }
      else { [Handwritten references are shown only in the complete checking copy, not in the note-style submission.] }
    block(width: 100%, above: 6pt, below: 6pt, review-note)
    if meta.at("output_part", default: "complete") == "complete" { slots.at("bib_manual", default: none) }
  }
  if authors.len()>0{
    v(10pt)
    set text(font:zh-serif,size:12pt)
    let postal=get("postal_codes").replace("；",";").split(";")
    let rows=authors.enumerate().map(((i,a))=>{
      let unit=a.affiliation_list.map(u=>u.name).dedup().join("；")
      let zip=postal.at(i,default:"")
      let mail=a.at("email",default:"")
      [#a.name#if unit not in (none,""){[，#unit]}#if zip!=""{[（#zip）]}#if mail!=""{[，#mail]}]
    })
    par([〔作者#rows.join("；")#if get("author_bio")!=""{[，#get("author_bio")]}〕])
  }
  if "abstract-en" in slots or get("title_en")!=""{
    v(16pt)
    if get("title_en")!=""{block(width:100%,sticky:true,below:6pt,cen(fmt(get("title_en"),s:12pt,f:latin-serif,w:"bold")))}
    if authors.any(a=>a.at("name_en",default:"")!=""){block(width:100%,sticky:true,below:6pt,cen(fmt(authors.map(a=>a.at("name_en",default:"")).filter(n=>n!="").join(", "),s:11pt,f:latin-serif)))}
    set text(font:latin-serif,size:11pt,lang:"en")
    set par(first-line-indent:(amount:2em,all:true),leading:6.4pt,spacing:6.4pt)
    if "abstract-en" in slots{[*Abstract:* #slots.at("abstract-en")]}
    if meta.keywords_en_list.len()>0{par([*Key words:* #meta.keywords_en_list.join("; ")])}
  }
}
