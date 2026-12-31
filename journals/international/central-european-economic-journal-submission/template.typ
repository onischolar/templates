#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=meta.authors
  let local=meta.lang_code=="en"
  let T(en,l)=if local{l}else{en}
  let F=T("Figure","Figure")
  let TB=T("Table","Table")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:10mm,all:true),leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:20.7pt,below:15.6pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:12pt,style:"italic",weight:"regular")
  show figure.where(kind:image):set figure(supplement:[#F])
  show figure.where(kind:table):set figure(supplement:[#TB])
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show figure.caption:set block(width:100%,sticky:true,above:5pt,below:5pt)
  show figure.caption:set align(left)
  set table(align:left+top)
  show table:set par(first-line-indent:0pt,leading:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set math.equation(numbering:"(1)")
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let appword=T("Appendix","Appendix")
  let app-heading(..nums)=if nums.pos().len()==1{[#appword #numbering("A",nums.pos().first()):]}else{numbering("A.1",..nums.pos())}
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering==app-heading{
      link(it.target,[#appword #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:app-heading,supplement:[#appword])
    let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:nr)
    show figure.where(kind:table):set figure(numbering:nr)
    set math.equation(numbering:n=>[(#nr(n))])
    show heading.where(level:1,numbering:app-heading):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  let bib-section(n)=if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
    heading(level:1,numbering:none,n)
    render-bib(slots.bibliography,leading:15.6pt,entry-spacing:15.6pt)
  }
  let authors()=if not meta.is_blind{
    set par(first-line-indent:0pt)
    for a in au{
      text(weight:"bold",a.name);parbreak()
      if has(a.at("affiliation",default:"")){a.at("affiliation",default:"");parbreak()}
      if has(a.at("orcid",default:"")){a.at("orcid",default:"");parbreak()}
      if has(a.at("email",default:"")){a.at("email",default:"");parbreak()}
    }
    s("author-note")
  }
  let abstract(n,b,kw)={
    if has(b){heading(level:1,numbering:none,n);block(sticky:has(kw),b)}
    if has(kw){parbreak();[#text(weight:"bold",T("Keywords","Keywords")): #kw]}
  }
  let part=g("export_part")
  let private-fields()=if not meta.is_blind{
    authors()
    if has(g("postal_address")){g("postal_address");parbreak()}
    field([Acknowledgments],s("acknowledgements"))
    heading(level:1,numbering:none,[Funding])
    if has(s("funding")){s("funding")}else if g("funding_status")=="none"{[This research received no external funding.]}
    field([Ethics],s("ethics-statement"))
    field([Data],s("data-availability"))
    field([Conflict of interest details],s("private-coi"))
  }
  let frontmatter()={
    align(center,text(size:14pt,weight:"bold",meta.title))
    abstract([Abstract],s("abstract"),meta.keywords_list.join(", "))
    if has(g("jel_codes")){parbreak();[*JEL codes:* #g("jel_codes")]}
  }
  let plain-alt(x)={
    if x.func()==image{x.at("alt",default:none)}
    else if x.has("children"){x.children.map(plain-alt).find(a=>a!=none)}
    else if x.has("body"){plain-alt(x.body)}
    else{none}
  }
  let txt(x)=if x==none{""}else if x.func()==text{x.text}else if x.has("children"){x.children.map(txt).join()}else if x.has("body"){txt(x.body)}else{""}
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  if part=="cover"{
    align(center,strong([Cover letter]))
    align(center,meta.title)
    if not meta.is_blind{s("cover-letter")}
  }else if part=="title"{
    frontmatter();private-fields()
  }else if part=="alt"{
    set page(paper:"a4",flipped:true,margin:(top:22.5mm,right:25mm,bottom:15mm,left:20mm),numbering:none)
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
    // Capture marks in natural manuscript order without rendering a second body.
    show footnote.entry: none
    set footnote.entry(separator:[])
    let collect(content, appendix:false)={
      show heading:it=>context{
        if appendix and it.level==1{counter(figure.where(kind:image)).update(0)}
        [#metadata(counter(heading).at(it.location()))<ceej-section>]
      }
      show figure:it=>context{
        if it.kind==image{
          let p=oni-parts(it)
          let c=if p==none{if it.caption==none{[]}else{it.caption.body}}else{p.title}
          let a=plain-alt(if p==none{it.body}else{p.body})
          [#metadata((number:if appendix{numbering("A.1",counter(heading).get().first(),counter(figure.where(kind:image)).at(it.location()).first())}else{str(counter(figure.where(kind:image)).at(it.location()).first())},caption:c,alt:a,sec:if appendix{numbering("A",counter(heading).get().first())}else{counter(heading).get().map(str).join(".")}))<ceej-image>]
        }
      }
      show text:it=>none
      show table:it=>none
      show math.equation:it=>none
      show footnote:it=>none
      show footnote.entry:none
      pdf.artifact(content)
    }
    collect({s("introduction");s("body");s("conclusion");s("figures");s("tables")})
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    collect(s("appendix"),appendix:true)
    align(center,strong([Alt-text Submission Form]))
    align(center,meta.title)
    context{
      let rows=query(<ceej-image>).map(x=>x.value)
      table(columns:(1323fr,1205fr,3486fr,4383fr,3880fr),align:left+top,stroke:.5pt,
        table.header([Chapter no.],[Figure no.],[Caption],[Alt text (ca 150 signs including spaces)],[Long description (OPTIONAL)]),
        ..rows.map(x=>(x.sec,x.number,x.caption,if x.alt==none or x.alt==txt(x.caption){[Not supplied — add meaningful alt text.]}else{x.alt},[])).flatten())
    }
  }else{
    if part=="complete"{frontmatter();private-fields();pagebreak(weak:true)}
    frontmatter()
    if not meta.is_blind and part!="complete"{private-fields()}
    if has(s("introduction")) { heading(level: 1, [Introduction]); s("introduction") }
    s("body")
    if has(s("conclusion")) { heading(level: 1, [Conclusions]); s("conclusion") }
    heading(level:1,numbering:none,[Declarations])
    block(sticky:true,strong([Conflict of interest]))
    if has(s("competing-interests")){s("competing-interests")}else if g("conflict_status")=="none"{[The author(s) declare no conflict of interest.]}
    block(sticky:true,strong([Use of generative AI]))
    if has(s("ai-declaration")){s("ai-declaration")}else if g("ai_status")=="none"{[No generative AI tools were used in the preparation of this manuscript.]}
    bib-section([References])
    appendix()
    s("figures");s("tables");s("figure-legends")
  }
}
