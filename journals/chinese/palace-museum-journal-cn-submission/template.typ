#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:), slots:(:))={
  let other-style = meta.at("style", default: none) not in (none, "", "https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6/%E4%B8%AD%E5%9B%BD%E7%A4%BE%E4%BC%9A%E7%A7%91%E5%AD%A6.csl")
  let named=meta.at("is_blind",default:false)!=true
  let has(x)=x not in (none,"",[],())
  let get(k)=meta.at(k,default:none)
  let slot(k)=slots.at(k,default:none)
  let aa=if named {meta.at("authors",default:())}else{()}
  let pname(a)=a.at("name",default:"")
  let enname(a)=a.at("name_en",default:"")
  let author-page=named and get("output")=="author-page"
  let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name)).dedup(key:u=>u.name)
  let band(c)=block(sticky:true,below:8pt,{set par(first-line-indent:0pt);text(font:zh-sans,size:16pt,weight:"bold",c)})
  let field(label,content,face:zh-serif)=if has(content){
    set text(font:face,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    [#strong(label)#h(.35em)#content]
  }
  let title-face(c,face:zh-sans,size:18pt)=block(sticky:true,above:5pt,below:7pt,{
    set par(first-line-indent:0pt,justify:false)
    text(font:face,size:size,top-edge:size,bottom-edge:0pt,weight:"bold",c)
  })
  set document(title:meta.title,author:aa.map(pname))
  set page(paper:"a4",margin:25.4mm,header:none,footer:none)
  set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set par(first-line-indent:0pt)
  show heading:set text(font:zh-sans,weight:"bold")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图],numbering:"一")
  show figure.where(kind:table):set figure(supplement:[表],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set block(breakable:true)
  show figure.where(kind:image): it => context {
    let step=text.size+par.leading
    if it.placement==none {
      block(above:step,below:step,it)
    } else {
      set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()))
      it
    }
  }
  set figure.caption(separator:h(.65em))
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  set table(stroke:(x:none,y:.5pt),align:center,inset:(x:5pt,y:3pt))
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind==image{
      let n=e.counter.at(e.location())
      link(e.location(),[〔图#numbering(e.numbering,..n)〕])
    }else{r}
  }
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"［1］")
  set footnote.entry(separator:line(length:28%,stroke:.45pt),clearance:7pt,gap:4pt,indent:0pt)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let tag=<palace-cite-note>
  let cites(x)=if not other-style and (x.func()==link and repr(x.dest).starts-with("<oni-ref-")) {(x.dest,)}
    else if x.has("children"){x.children.map(cites).flatten().dedup()}
    else if x.has("body"){cites(x.body)}else{()}
  show footnote:n=>context{
    [#metadata((loc:n.location(),refs:cites(n.body)))#tag]
    n
  }
  show footnote.entry:e=>context{
    let hit=query(tag).find(x=>x.value.loc==e.note.location())
    if not other-style and hit!=none{
      let used=query(selector(tag).before(hit.location(),inclusive:false)).map(x=>x.value.refs).flatten()
      for id in hit.value.refs.filter(k=>k not in used){[#metadata(none)#id]}
    }
    e
  }
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block

  if author-page {
    title-face([作者信息])
    field([文章题名：],meta.title)
    field([英文题名：],get("title_en"),face:latin-serif)
    for a in aa{
      field([姓名：],pname(a))
      field([英文姓名：],enname(a),face:latin-serif)
      let u=units(a)
      if u.len()>0{field([作者单位：],u.map(x=>x.name).join("；"))}
      let tr=u.map(x=>x.at("name_en",default:none)).filter(has)
      if tr.len()>0{field([英文单位：],tr.join("; "),face:latin-serif)}
      let email=a.at("email",default:"")
      if has(email){field([电子邮箱：],link("mailto:"+email,email),face:latin-serif)}
    }
    field([],get("author_details"))
  }else{
    let fun=get("funding")
    title-face([#meta.title#if named and has(fun){footnote(numbering:"*",fun)}])
    if named and has(fun){counter(footnote).update(0)}
    if aa.len()>0{field([],aa.map(pname).filter(has).join("　"))}
    field([内容提要：],slot("abstract"))
    field([关键词：],meta.at("keywords_list",default:()).join("　"))
    title-face(get("title_en"),face:latin-serif,size:14pt)
    let ena=aa.map(enname).filter(has)
    if ena.len()>0{field([],ena.join(", "),face:latin-serif)}
    field([Abstract:],slot("abstract-en"),face:latin-serif)
    field([Keywords:],meta.at("keywords_en_list",default:()).join("; "),face:latin-serif)
    v(8pt)
    slot("body")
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
      render-appendix(slot("appendix"),heading-style:band)
    }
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
    if named and has(slot("acknowledgements")){band([附记]);slot("acknowledgements")}
  }
}
