#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let oni-export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { text(tw) }
    else if meta.at("lang_code", default: "en") == "zh" { text(cn) }
    else { text(en) }
  }
  show: oni-academic-defaults
  let get(k, default: "") = meta.at(k, default: default)
  let slot(k) = slots.at(if meta.is_blind and k in ("data-availability",) {k+"-blind"} else {k}, default: none)
  let has(k) = slot(k) not in (none, [], [ ])
  let mode = get("document_mode", default:"manuscript")
  let is-title = mode == "title-page"
  let is-main = mode == "manuscript"
  let named = not meta.is_blind
  let authors = if named { meta.authors } else { () }
  let affname(u) = if u.at("name_en",default:"") != "" { u.name_en } else { u.at("name",default:"") }
  let units(a) = a.at("affiliation_list",default:()).map(affname).filter(x=>x!="").dedup()
  let all-units = authors.map(units).flatten().dedup()
  let part(k,title) = {
    if has(k) {
      let content=slot(k)
      let cs=content.fields().at("children",default:(content,))
      if not cs.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1) { heading(numbering:none,title) }
      content
      parbreak()
    }
  }
  let field(k,title) = {
    let v=get(k)
    if v not in ("",none,[]) { [#strong(title) #v]; parbreak() }
  }
  set document(title:meta.title, author:authors.map(a=>a.name))
  set page(paper:"us-letter", margin:1in, numbering:"1", number-align: bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading: set text(size:12pt,weight:"bold")
  show heading: set block(above:24.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2): set text(weight:"bold")
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5): set text(weight:"regular")
  show heading.where(level:6): set text(weight:"regular",style:"italic")
  show heading.where(level:1): it => block(width:100%,sticky:true,upper(it.body))
  show heading.where(level:4): it => [#text(weight:"bold",style:"italic",it.body). #h(.3em)]
  show heading.where(level:5): it => [#text(weight:"regular",style:"italic",it.body). #h(.3em)]
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if get("line_numbers",default:true)
  show raw: set par.line(numbering:none)
  show figure: set par.line(numbering:none)
  show footnote.entry: set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.caption: it => block(width:100%,sticky:it.position==top,align(left,it))
  show figure: set block(above:18.6pt,below:18.6pt)
  set table(align:left+top,inset:(x:4pt,y:5pt))
  show table.cell: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  show footnote.entry: set text(size:10pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set footnote.entry(clearance:14pt,gap:5pt)

  let art-kind = if mode == "tables-file" { table } else { image }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let alt=graphic-alt(body).filter(a=>a not in (none,"",number-text(title)))
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},alt:alt))<proof-art>])
      if not source-only{block(width:100%,align(left,text(style:"italic",[#f.supplement #n is supplied separately.])))}
    }
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:none,alt:(i.at("alt",default:none),).filter(a=>a not in (none,""))))<proof-art>#if not source-only{[Figure artwork is supplied separately.]}])
    show table:it=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:it,title:none,translated:none,note:none,footnotes:none,alt:()))<proof-art>#if not source-only{[Table is supplied separately.]}])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<proof-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-mark(n)={let ss=("*","†","§","#");ss.at(calc.rem(n - 1,4))*calc.ceil(n/4)}
  let table-body(body)=context{
    let start=here()
    counter("gsa-table-note").update(0)
    {
      show footnote:f=>{
        counter("gsa-table-note").step()
        context{
          let mark=table-mark(counter("gsa-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<gsa-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<gsa-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  set footnote.entry(separator:none) if mode in ("figures-file","tables-file","alt-text")
  show footnote.entry:e=>context if not query(<proof-source-note>).any(m=>m.value==e.note.location()) and not query(<gsa-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let appendix()=if has("appendix"){
    let material=slot("appendix")
    let cs=material.fields().at("children",default:(material,))
    let cuts=range(cs.len()).filter(i=>cs.at(i).func()==heading and cs.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#(letter+str(n)))])
        show heading.where(level:1):h=>block(width:100%,sticky:true,upper([Appendix #letter. #h.body]))
        if cuts.len()==0{heading[Appendix];material}else{cs.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:cs.len())).join()}
      }
    }
  }
  let sections()={
    part("abstract","Abstract")
    if meta.keywords_list.len()>0{[*Keywords:* #meta.keywords_list.join(", ")];parbreak()}
    part("introduction","Introduction")
    part("methods","Materials and Methods")
    part("results","Results")
    if has("body"){oni-run-in-headings(slot("body"));parbreak()}
    part("discussion","Discussion")
    part("conclusion","Conclusions")
    slot("tables");slot("figures")
    appendix()
  }
  let art-source()={sections();if named{slot("acknowledgements");slot("funding")};slot("data-availability");if named{slot("competing-interests")};slot("figure-legends")}
  let art-proof()={
    capture(art-source(),source-only:true)
    context{
      let items=query(<proof-art>).map(m=>m.value).filter(m=>m.kind==art-kind)
      if items.len()>0{heading(numbering:none,if mode=="alt-text"{[Figure alternative text]}else if art-kind==image{[Figures]}else{[Tables]})}
      for item in items{
        let cap=if item.n!=none or item.title!=none{block(width:100%,sticky:art-kind==table,above:5pt,below:5pt,[#if item.n!=none{[#item.supplement #item.n. ]}#if item.title!=none{item.title}])}
        if mode=="alt-text"{
          let alt=item.alt.filter(a=>a not in (none,"",number-text(item.title)))
          block(width:100%,[#item.supplement #item.n: #if alt.len()>0{alt.join("; ")}else{[Alternative text not supplied.]}])
        }else{
          if art-kind==table{cap;table-body(item.body)}else{align(center,item.body);cap}
          for c in (item.translated,item.note){if c!=none{block(width:100%,c)}}
          if item.footnotes!=none{item.footnotes}
          parbreak()
        }
      }
    }
  }
  let legends()=context{
    let figs=query(<proof-art>).map(m=>m.value).filter(m=>m.kind==image and m.title!=none)
    if figs.len()>0{heading(numbering:none)[Figure legends]}
    for item in figs{
      block(width:100%,[#item.supplement #item.n. #item.title])
      for c in (item.translated,item.note){if c!=none{block(width:100%,c)}}
      if item.footnotes!=none{item.footnotes}
    }
  }
  if mode=="cover-letter" or mode=="response-to-reviewers"{if named{heading(numbering:none,if mode=="cover-letter"{[Cover letter]}else{[Response to reviewers]});if meta.title!=""{block(meta.title)};slot(mode)}}
  else if mode == "supplement" {
    if meta.title!="" {block(below:12pt,text(size:18pt,weight:"regular",meta.title))}
    set figure(numbering:"S1");set math.equation(numbering:"(S1)");part("supporting-information","Supporting information")
    if (has("supporting-information") or has("appendix")) and has("bibliography") {
      heading(numbering:none)[References Cited]
      render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
    }
  } else if mode in ("figures-file","tables-file","alt-text") {
    art-proof()
  } else {
  if meta.title!="" {
    block(width:100%,below:12pt,sticky:authors.len()>0,text(size:18pt,weight:"regular",meta.title))
  }
  if authors.len()>0 {
    {
      set par(first-line-indent:0pt,justify:false)
      block(width:100%,below:8pt,{
        for (i,a) in authors.enumerate() {
          if i>0 { if i==authors.len()-1 { [ and ] } else { [, ] } }
          strong(a.name)
          let marks=units(a).map(u=>str(all-units.position(q=>q==u)+1))
          if marks.len()>0 {super(marks.join(","))}
        }
      })
      for (i,u) in all-units.enumerate() {
        emph([#super(str(i+1)) #u]);parbreak()
      }
      let contacts=authors.filter(a=>a.at("corresponding",default:false))
      if contacts.len()==0 {
        let eligible=authors.filter(a=>a.at("email",default:"") not in ("",none))
        contacts=if eligible.len()>0 {(eligible.first(),)} else {()}
      }
      for a in contacts {
        [*Corresponding author:* #a.name]
        let email=a.at("email",default:"")
        if email not in ("",none) {[, #link("mailto:"+email,email)]}
        parbreak()
      }
      field("journal_name","Journal:")
      if has("correspondence") {slot("correspondence");parbreak()}
    }
  }
  if not is-title {

  if is-main{
    {
      show footnote.entry:none
      show footnote:f=>[ [Footnote text: #f.body] ]
      capture(sections())
    }
  }else{sections()}
  if named {part("acknowledgements", "Acknowledgements")}
  if named {part("funding", "Funding")}
  part("data-availability", "Data availability statement")
  if named {part("competing-interests", "Conflicts of interest")}
  if has("bibliography") {
    heading(numbering:none)[References Cited]
    render-bib(slots.bibliography,size:12pt,leading:15.6pt,entry-spacing:16.6pt)
  }

  if is-main{
    legends()
    part("figure-legends","Additional figure legends")
    if has("supporting-information"){block([Supporting information is supplied separately.])}
    if has("cover-letter"){block([Cover letter is supplied separately.])}
    if has("response-to-reviewers"){block([Response to reviewers is supplied separately.])}
  }else{
    part("figure-legends","Figure legends")
    part("supporting-information","Supporting information")
    if named{part("cover-letter","Cover letter");part("response-to-reviewers","Response to reviewers")}
  }
  }
  }
}
