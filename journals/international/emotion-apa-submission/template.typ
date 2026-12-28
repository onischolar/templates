#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file = g("document_part",d:"manuscript")
  let mode=if selected-file=="masked" {"manuscript"} else {selected-file}
  let named = not meta.is_blind and mode in ("manuscript","title","review-copy","cover","data-sheet")
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title: title, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",header:context {
    set text(size:12pt)
    set par(first-line-indent:0pt)
    grid(columns:(1fr,auto),if has(g("short_title")){upper(g("short_title"))}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:2):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:3):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:6):set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading.where(level:1):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:6):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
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
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
        align(left,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)])
      })
    }else{c}
  }
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show table: set text(size:12pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true): oni-raw-block

  let first-title(t:title) = {
    if has(t) { block(width:100%,below:15.6pt,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract() = {
    if available("abstract") {
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        s("abstract")
      }
      parbreak()
    }
    if meta.keywords_list.len()>0 { block(width:100%, [#h(.5in)#emph[Keywords:] #meta.keywords_list.join(", ")]) }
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
    if available("author-note") or available("contact-details") or authors.any(a=>("email","orcid","phone","address").any(k=>has(a.at(k,default:"")))) {
        v(24pt)
        heading(numbering:none)[Author Note]
        s("author-note")
        s("contact-details")
        for a in authors {
          let fields=("orcid","address","email","phone").map(k=>a.at(k,default:"")).filter(has)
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
        render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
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
          show heading.where(level:1): it=>block(width:100%,above:12pt,below:15.6pt,sticky:true,align(center,[#strong[Appendix#if count>1{[ #letter]}]#linebreak()#if it.body!=[Appendix]{strong(it.body)}]))
          if cuts.len()==0 {heading(level:1,[Appendix])}
          flow(pieces.slice(start,end).join(),levels:(4,5))
        }
      }
    }
  }

  if mode=="title" {if named{title-page();private()}else{first-title()}}
  else if mode=="supplement" {suppl();if available("supplement"){refs()}}
  else if mode=="abstract" {first-title();abstract()}
  else if mode=="cover" {first-title(t:[Cover letter]);if named{ident();s("cover-letter")}}
  else {
    if named{title-page()}else{first-title()}
    if available("abstract") or meta.keywords_list.len()>0 {pagebreak(weak:true);abstract()}
    if available("body") and (has(title) or available("abstract")){pagebreak(weak:true)}
    let material=s("body")
    let pieces=if has(material) and material.has("children"){material.children}else{(material,)}
    let intro=pieces.find(v=>v!=none and v.func()==heading)
    let begins-intro=intro!=none and intro.body in ([Introduction],[INTRODUCTION])
    if not begins-intro and has(material){first-title()}
    {
      show heading.where(level:1):it=>if begins-intro and it.body in ([Introduction],[INTRODUCTION]) {first-title()}else{it}
      flow(material,levels:(4,5))
    }
    section("Transparency and Openness","transparency-blind");section("Constraints on Generality","constraints-on-generality")
    if named{private()}
    refs()
    appendix()
    
    if mode=="review-copy"{section("Supplementary material","supplement")} else if mode == "manuscript" {
      if slots.at("supplement", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supplementary material: Submit this separately. Select “Supplementary material” under Export file to create it.", "补充材料需另交。请在“导出文件”中选择“独立补材”生成文件。", "補充材料須另行提交。請在「匯出檔案」中選擇「獨立補材」產生檔案。")))
    }
    }
  }
}
