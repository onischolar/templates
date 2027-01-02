#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let profile=meta.at("submission_profile",default:"general")
  let output=meta.at("document_part",default:"article")
  let bpr=profile=="bpr-original"
  let jpcrd=profile=="jpcrd"
  let slots = if meta.is_blind {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ethics-approval", "ethics-approval-blind"),("competing-interests","competing-interests-blind"),("ai-declaration","ai-declaration-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let has(k)=slots.at(k,default:none) not in (none,[],[ ],"")
  let oni-export-notice(en, zh, tw) = {
    let lang = meta.at("lang", default: "en-US")
    let code = meta.at("lang_code", default: "en")
    text(style:"italic", if lang in ("zh-TW","zh-HK","zh-Hant") { tw } else if code=="zh" { zh } else { en })
  }
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let affiliations(a)=a.at("affiliation_list",default:()).map(u=>{let en=u.at("name_en",default:"");if en!=""{en}else{u.at("name",default:"")}}).filter(x=>x!="").dedup()
  let units = authors.map(affiliations).flatten().dedup()
  let n(u) = str(units.position(x => x == u) + 1)
  let contacts = authors.filter(a => a.at("corresponding", default: false))
  let label-stop(..c) = {
    let seq = c.pos()
    if jpcrd{if seq.len()>4{[]}else{numbering("1.1.",..seq)}}else{numbering(("I.", "A.", "1.", "a.").at(calc.min(seq.len(), 4) - 1), seq.last())}
  }
  let sect(k, title) = {
    if k in slots {
      if k=="conclusion"{let section-content=slots.at(k)
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      for it in section-nodes {
        if it.func()==heading and it.depth==1 and not jpcrd { {set heading(numbering:none,outlined:false);it} } else {it}
      }
    } else { heading(outlined:false,numbering:if jpcrd{label-stop}else{none},title);section-content }}else{heading(outlined: false, numbering: none, title)
      slots.at(k)}
    }
  }
  let note-section(k, title, required:false) = {
    if required or k in slots {
      heading(level: 2, outlined: false, numbering: none, title)
      slots.at(k,default:[])
    }
  }
  set document(title: meta.title, author: authors.map(a => a.name))
  set page(paper: "us-letter", margin: (x: 1in, top: 1in, bottom: 55pt), numbering: "1", number-align: bottom + center)
  set text(font: latin-serif, size: 12pt, lang: "en", top-edge: 1em, bottom-edge: 0pt)
  set par(first-line-indent: (amount: 12pt, all: false), justify: true, leading: 9pt, spacing: 6pt)
  set heading(numbering: label-stop)
  set heading(supplement:[Sec.]) if jpcrd
  show heading: set block(sticky: true, above: 15pt, below: 8pt)
  show heading: set text(weight: "bold", size: 12pt)
  show heading.where(level: 1): set text(font: latin-sans)
  show heading.where(level: 3): set text(style: "italic")
  show heading.where(level: 4): set text(style: "italic", weight: "regular")
  show footnote: f => [ (#f.body)]
  set footnote.entry(separator: [], clearance: 0pt, gap: 0pt)
  show footnote.entry: _ => []
  set math.equation(numbering: "(1)", number-align: right)
  show figure.where(kind: table): set figure.caption(position: top)
  show figure.where(kind: table): set figure(supplement: [TABLE], numbering: "I")
  show figure.where(kind: image): set figure(supplement: [FIG.])
  set figure.caption(separator: [. ])
  show figure.caption.where(kind:table): set align(left)
  show figure.caption.where(kind:table): it => block(width:100%,sticky:true,it)
  show figure.caption: set text(size: 10pt)
  show figure.caption: set par(first-line-indent: 0pt, justify: true, leading: 5pt)
  set table(inset: (x: 3pt, y: 3pt))
  show table: set text(size: 10pt)
  show figure.where(kind: image): f => f
  let table-notes(body,id,note:none)={
    counter("aip-table-note").update(0)
    context{
      {show footnote:f=>{
        counter("aip-table-note").step()
        context{let mark=numbering("a)",counter("aip-table-note").get().first());[#super(mark)#metadata((id:id,mark:mark,body:f.body))<aip-table-note>]}
      };body}
      if note!=none{block(note)}
      for item in query(<aip-table-note>).filter(m=>m.value.id==id){block(width:100%,above:3pt,text(size:10pt,[#super(item.value.mark) #item.value.body]))}
    }
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-notes(p.body,f.location(),note:p.note)
    let whole=block({set par(first-line-indent:0pt);oni-figure-layout((..p,body:body,note:none,footnotes:none))})
    if f.placement==none{whole}else{place(f.placement,scope:f.scope,float:true,whole)}
  }
  show regex("[!-~]{53,}"): s => s.text.clusters().chunks(10).map(x => x.join("")).join(sym.zws)
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let alt-line(values:())=block(width:100%,above:3pt,text(size:10pt,[*Alt text:* #if values.len()==0{[Please add alternative text for readers who cannot see this element.]}else{values.join("; ")}]))
  let supplemental(content)={
    if profile not in ("apm","jor"){return content}
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      f
      if f.kind==image{
        let values=image-alt-values(if p==none{f.body}else{p.body}).filter(a=>a not in (none,"") and (p==none or p.title==none or a!=number-text(p.title))).dedup()
        alt-line(values:values)
      }else if p!=none and (p.note==none or not lower(number-text(p.note)).contains("alt text:")){alt-line()}
    }
    content
  }
  let supplement-only = meta.at("supplement_only", default: false) and output=="article"
  let named = {
    if authors.len() > 0 {
      block(below: 7pt, authors.map(a => {
        let refs = affiliations(a).sorted(key: u => units.position(x => x == u)).map(n)
        [#a.name#if refs.len() > 0 { super(refs.join(",")) }]
      }).join(", ", last: ", and "))
      for u in units { block(below: 3pt, emph[#super(n(u) + ")")#h(2pt)#u]) }
      if "title-note" in slots { block(below: 4pt)[#strong[Note:] #slots.at("title-note")] }
      for (i, a) in contacts.enumerate() {
        let mail = a.at("email", default: "")
        if mail != "" { block(below: 6pt)[#super(numbering("a)", i + 1)) Electronic mail: #link("mailto:" + mail, mail)] }
      }
      slots.at("author-notes", default: [])
      slots.at("author-note", default: [])
      slots.at("present-address", default: [])
      for a in authors{
        for (k,label) in (("present_address","Present address"),("address","Postal address"),("note","Author note"),("orcid","ORCID")){
          let v=a.at(k,default:"")
          if v not in (none,"") and v not in affiliations(a){block(below:4pt,text(size:10pt,[#a.name — #label: #v]))}
        }
      }
    }
  }
  let cover()={
    heading(numbering:none)[Cover Letter]
    if meta.title!=""{block(strong(meta.title))}
    if not meta.is_blind{named;slots.at("cover-letter",default:[])}
  }
  if output=="cover"{cover();return}
  if supplement-only {
    block(sticky: true, below: 12pt, text(size: 15pt, weight: "bold")[Supplementary Material for])
    block(below: 10pt, strong(meta.title))
    pad(left: .5in, named)
    supplemental(if has("supplementary-content") or has("supplementary"){slots.at("supplementary-content",default:[]);slots.at("supplementary",default:[])}
    else if "appendix" in slots { slots.appendix }
    else { slots.body })
    if slots.at("bibliography",default:none) not in (none,[]) {
      heading(outlined:false,numbering:none)[References]
      render-bib(slots.bibliography, size:12pt, leading:6pt, entry-spacing:4pt)
    }else if has("bib_manual"){heading(numbering:none)[References];slots.bib_manual}
  } else {
    if meta.at("preprint_identifier", default: "") != "" {
      align(right, text(size: 10pt, meta.preprint_identifier))
      v(10pt)
    }
    if meta.title != "" { block(sticky: true, below: 6pt, text(font: latin-sans, weight: "bold", meta.title)) }
    pad(left: .5in, {
      set par(first-line-indent: 0pt, justify: false, leading: 7pt)
      named
      if meta.at("manuscript_date", default: "") != "" {
        block(below: 9pt, text(size: 10pt)[(Dated: #meta.manuscript_date)])
      }
      if "abstract" in slots {
        let invalid-abstract=state("aip-invalid-abstract",false)
        {
          show figure: it=>{invalid-abstract.update(true);it}
          show table: it=>{invalid-abstract.update(true);it}
          show image: it=>{invalid-abstract.update(true);it}
          show math.equation.where(block:true): it=>{invalid-abstract.update(true);it}
          show footnote: it=>{invalid-abstract.update(true);it}
          show ref: it=>{invalid-abstract.update(true);it}
          block(below:6pt,slots.abstract)
        }
        context if invalid-abstract.get(){
          block(width:100%,above:4pt,below:6pt,oni-export-notice(
            "AIP abstracts must not contain figures, tables, displayed equations, footnotes or references. Move these elements into the manuscript text before submitting.",
            "AIP 摘要不能包含图、表、独立公式、脚注或参考文献引用。请在投稿前将这些内容移入正文。",
            "AIP 摘要不可包含圖、表、獨立公式、註腳或參考文獻引用。請在投稿前將這些內容移入正文。"
          ))
        }
      }
      if meta.keywords != "" { block(above: 7pt)[#strong[Keywords:] #meta.keywords] }
    })
    if (meta.title != "" or authors.len() > 0 or meta.at("preprint_identifier", default: "") != "" or meta.at("manuscript_date", default: "") != "" or slots.at("abstract", default: none) not in (none, [], [ ]) or meta.keywords != "") and slots.body != [] { pagebreak(weak: true) }
    if has("lead-paragraph"){block(strong(slots.at("lead-paragraph")))}
    if has("nomenclature"){sect("nomenclature",[List of Symbols])}
    let prose(doc)={
      let items=doc.at("children",default:(doc,))
      let pending=()
      let markers=()
      let flush(pending,markers)={
        for h in pending{block(width:100%,height:0pt,above:0pt,below:0pt,sticky:true,{show heading:_=>[];h})}
        for marker in markers{marker}
        text(weight:"regular",pending.map(h=>h.body+[. ]).join())
      }
      for n in items{
        if n.func()==heading{pending.push(n)}
        else if pending.len()>0 and n.func() in (parbreak,[ ].func()){}
        else if pending.len()>0 and n.func() in ((context none).func(),metadata){markers.push(n)}
        else{if pending.len()>0{flush(pending,markers);pending=();markers=()};n}
      }
      if pending.len()>0{flush(pending,markers)}
    }
    {
      if meta.at("letter_format",default:false) {
        set heading(numbering:none)
        prose(slots.body)
      } else {slots.body}
    }
    if meta.at("letter_format",default:false) {set heading(numbering:none);prose(slots.at("conclusion",default:[]))}
    else {sect("conclusion", [CONCLUSIONS])}
    if has("methods"){sect("methods",[METHODS])}else if bpr{
      let nodes=slots.body.at("children",default:(slots.body,))
      if not nodes.any(e=>e.func()==heading and lower(number-text(e.body)) in ("methods","method","materials and methods","experimental methods")){heading(numbering:none)[METHODS]}
    }
    sect("supplementary-material", [SUPPLEMENTARY MATERIAL])
    if output=="article" and (has("supplementary-content") or has("supplementary")){block(width:100%,oni-export-notice("Supplementary material is supplied separately.","补充材料另交。","補充材料另交。"))}
    if output=="article" and not meta.is_blind and has("cover-letter"){block(width:100%,oni-export-notice("Cover letter is supplied separately.","投稿信另交。","投稿信另交。"))}
    if not meta.is_blind { sect("acknowledgements", [ACKNOWLEDGMENTS]) }
    heading(outlined:false,numbering:none)[AUTHOR DECLARATIONS]
    note-section("competing-interests",[Conflict of Interest],required:true)
    note-section("ethics-approval",[Ethics Approval],required:bpr)
    if not meta.is_blind{
      heading(level:2,outlined:false,numbering:none)[Author Contributions]
      slots.at("author-contributions",default:[])
      slots.at("credit",default:[])
    }
    note-section("ai-declaration",[AI use disclosure])
    heading(outlined:false,numbering:none)[DATA AVAILABILITY]
    slots.at("data-availability",default:[])
    if "appendix" in slots {
      let nodes=slots.appendix.fields().at("children",default:(slots.appendix,))
      let major=nodes.filter(it=>it.func()==heading and it.depth==1)
      counter(heading).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location()).first()
        block(width:100%,above:15pt,below:8pt,sticky:true,strong([Appendix #numbering("A",n): #h.body]))
      }
      set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
      if major.len()==0{heading(outlined:false,numbering:none)[Appendix A]}
      for node in nodes{
        if node.func()==heading and node.depth==1{counter(math.equation).update(0)}
        node
      }
    }
    if jpcrd and (has("bibliography") or has("bib_manual")){heading(numbering:none)[References]}
    if slots.at("bibliography",default:none) not in (none,[]) {
      render-bib(slots.bibliography, size: 12pt, leading: 6pt, entry-spacing: 4pt)
    }else if has("bib_manual"){slots.bib_manual}
  }
  if not supplement-only and (has("supplementary-content") or has("supplementary")){
    if output=="complete"{pagebreak(weak:true);heading(numbering:none)[SUPPLEMENTARY MATERIAL];supplemental({slots.at("supplementary-content",default:[]);slots.at("supplementary",default:[])})}
  }
  if not supplement-only and not meta.is_blind and has("cover-letter"){
    if output=="complete"{pagebreak(weak:true);cover()}
  }
}
