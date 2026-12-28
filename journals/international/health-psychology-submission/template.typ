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
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("manuscript","title","review-copy","cover")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  let face=g("body_font",d:"times")
  let body-size=if face=="times"{12pt}else{11pt}
  let lead=body-size*1.3
  let font-choice=if face=="arial"{("Arial",)+latin-sans}else if face=="calibri"{("Calibri",)+latin-sans}else{("Times New Roman",)+latin-serif}
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",header:context {
    set text(font:font-choice,size:body-size)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(g("short_title")){upper(g("short_title"))}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:font-choice,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading: set text(size:body-size,weight:"bold")
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set align(left)
  show heading.where(level:3): set text(style:"italic")
  show heading.where(level:4): it=>strong([#it.body. ])
  show heading.where(level:5): it=>strong(emph([#it.body. ]))
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:top)
  show figure.caption: c=>context {
    if c.kind in (table,image) {
      block(width:100%,sticky:true,{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        align(left,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)])
      })
    }else{c}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:body-size)
  show footnote.entry: set text(size:body-size)
  show footnote.entry: set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:lead,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract-parts=(("Objective","abstract-objectives"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
  let abstract-exists=available("abstract") or abstract-parts.any(pair=>available(pair.at(1)))
  let abstract() = {
    if abstract-exists {
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        if g("article_type",d:"empirical")=="other" and available("abstract"){
          s("abstract")
          parbreak()
        }
        for (label,key) in abstract-parts {
          if available(key) { [#strong[#label:] #s(key)];parbreak() }
        }
        if g("article_type",d:"empirical")=="empirical" and available("abstract"){s("abstract");parbreak()}
      }
      parbreak()
    }
    if meta.keywords_list.len()>0 { block(width:100%, [#h(.5in)#emph[Keywords:] #meta.keywords_list.join(", ")]) }
    section("Public Significance Statement","public-significance")
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors {
      block(width:100%,sticky:true,strong(a.name))
      for field in (affiliations(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")) {
        if has(field) { block(field) }
      }
      if a.at("corresponding",default:false) { block([Corresponding author]) }
    }
    if has(g("word_count")) { block([Word count: #g("word_count")]) }
    if has(g("short_title")) { block([Short title: #g("short_title")]) }
    section("Contact details","contact-details")
    section("Author note","author-note")
  }
  let disclosure-parts=(("Funding","funding"),("Conflicts of Interest","conflicts"),("Acknowledgments","acknowledgements"),("Data Availability","data-availability"),("Author Contributions","author-contributions"),("Ethics","ethics"),("Consent to Participate","consent-participate"),("Consent for Publication","consent-publication"),("AI Use","ai-declaration"))
  let title-page() = {
    v(48pt)
    first-title()
    if authors.len()>0 {
      let idx(a)=affiliations(a).map(u=>str(all-aff.position(v=>v==u)+1)).join(",")
      let distinct=all-aff.len()>1
      align(center,authors.map(a=>[#a.name#if distinct and idx(a)!=""{super(idx(a))}]).join(", ",last:" and "))
      for (i,u) in all-aff.enumerate() {
        block(width:100%,align(center,[#if distinct{super(str(i+1))}#u]))
      }
    }
    if available("author-note") or available("contact-details") or disclosure-parts.any(pair=>available(pair.at(1))) or authors.any(a=>("email","orcid","phone","address").any(k=>has(a.at(k,default:"")))) {
        v(24pt)
        heading(numbering:none)[Author Note]
        for a in authors {
          let orcid=a.at("orcid",default:"")
          if has(orcid){block([#a.name: #orcid])}
        }
        s("author-note")
        for (label,key) in disclosure-parts {
          if available(key){block(width:100%,[#strong[#label:] #s(key)])}
        }
        s("contact-details")
        for a in authors {
          let fields=("address","email","phone").map(k=>a.at(k,default:"")).filter(has)
          if fields.len()>0 {
            block(width:100%,[#a.name: #fields.join("; ")])
          }
        }
    }
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:body-size,leading:lead,entry-spacing:lead)
      } else { s("bib_manual") }
    }
  }
  let flow(x,levels:()) = {
    if has(x) { if levels.len()>0 { oni-run-in-headings(x,levels:levels) } else {x} }
  }
  let private() = {
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Declaration of conflicting interest","conflicts")
    section("Funding","funding")
    section("Data availability","data-availability")
    section("AI use statement","ai-declaration")
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    s("supplement")
    
  }

  let appendix() = {
    let material=s("appendix")
    if has(material) {
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count) {
        pagebreak(weak:true)
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:lead,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if it.body!=[Appendix]{strong(it.body)}]))
          if cuts.len()==0 {heading(level:1,[Appendix])}
          flow(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }

  if mode=="title" {if named{title-page()}else{first-title()}}
  else if mode=="supplement" {suppl();appendix();if available("supplement") or available("appendix"){refs()}}
  else if mode=="abstract" {abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter");section("Author Contributions","author-contributions")}}

  else {
    if named{title-page()}else{first-title()}
    if has(g("submission_date")){block(align(center,g("submission_date")))}
    if abstract-exists or available("public-significance") or meta.keywords_list.len()>0 {pagebreak(weak:true);abstract()}
    if available("body") and (has(title) or abstract-exists) {pagebreak(weak:true)}
    let doc=s("body")
    let bits=if has(doc) and doc.has("children"){doc.children}else{(doc,)}
    let heading-first=bits.find(v=>v!=none and v.func()==heading)
    let intro=heading-first!=none and heading-first.body in ([Introduction],[INTRODUCTION])
    if not intro and available("body"){first-title()}
    {
      show heading.where(level:1): it=>if intro and it.body in ([Introduction],[INTRODUCTION]) {first-title()}else{it}
    let material=s("body")
    let bits=if has(material) and material.has("children"){material.children}else{(material,)}
    let pos=bits.position(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Method],[Methods],[METHOD],[METHODS]))
    if available("transparency-blind") and pos!=none {
      let at=pos+1
      flow(bits.slice(0,at).join(),levels:(4,5))
      {if available("transparency-blind"){heading(level:2,numbering:none)[Transparency and Openness];s("transparency-blind");parbreak()}}
      flow(bits.slice(at).join(),levels:(4,5))
    } else {
      flow(material,levels:(4,5))
      {if available("transparency-blind"){heading(level:2,numbering:none)[Transparency and Openness];s("transparency-blind");parbreak()}}
    }
    }

    refs()
    appendix()
    if mode=="review-copy" {section("Supplementary material","supplement")} else if s("supplement") not in (none, [], [ ]) {
      block(width:100%,above:4pt,below:4pt,oni-export-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补材”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。"))
    }

  }
}
