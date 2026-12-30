#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"),) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, "", [], [ ])
  let mode = g("document_part",d:"manuscript")
  let cllt=g("journal_profile",d:"standard")=="corpus-linguistics-and-linguistic-theory"
  let ijld=g("journal_profile",d:"standard")=="international-journal-of-legal-discourse"
  let ipr=g("journal_profile",d:"standard")=="intercultural-pragmatics"
  let named = not meta.is_blind and mode in ("title", "review-copy", "cover", "manuscript", "declarations", "biography")
  let authors = if named { g("authors",d:()) } else { () }
  let title = g("title")
  let aff(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else {u.at("name",default:"")}).filter(has).dedup()
  let units = authors.map(aff).flatten().dedup()
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:8.7pt,spacing:12pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set text(size:14pt)
  show heading.where(level:3): set text(weight:"regular",style:"italic")
  show heading.where(level:4): set text(weight:"regular",style:"italic")
  show heading.where(level:5).or(heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): h=>if cllt{block(width:100%,sticky:true,emph(h.body))}else{h}
  show heading: set par(first-line-indent:0pt,leading:8.7pt,spacing:12pt)
  show heading: set block(width:100%,above:20pt,below:8.7pt,sticky:true)
  show figure.caption: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:image): set figure.caption(position:bottom)
  show figure.where(kind:table):set block(breakable:true)
  set figure(gap:8pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell: set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true): oni-raw-block
  let cllt-table(body)=context{
    let start=here()
    counter("cllt-table-note").update(0)
    {
      show footnote:f=>{
        counter("cllt-table-note").step()
        context{
          let mark=numbering("a",counter("cllt-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<cllt-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<cllt-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show footnote.entry:f=>context{if not (cllt or ipr) or not query(<cllt-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show: if cllt or ipr {oni-figures.with(layout:p=>{
    if p.kind==table{
      if p.number!=none{block(width:100%,sticky:true,[\[Place #p.number near here\]])}
      p.words;p.captions;cllt-table(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })}else{body=>body}
  let section(t,k) = {
    if has(s(k)) {
      heading(numbering:none,t)
      s(k)
      parbreak()
    }
  }
  let front-title(t:title) = if has(t) {block(width:100%,above:0pt,below:8.7pt,sticky:true,align(left,strong(t)))}
  let authors-block() = {
    set par(first-line-indent:0pt)
    for a in authors {
      let ids = aff(a).map(u=>str(units.position(v=>v==u)+1))
      block(width:100%,sticky:true,[#a.name#if (cllt or ipr) and a.at("corresponding",default:false){text("*")}#if ids.len()>0 {super(ids.join(","))}])
      if has(a.at("present_address",default:"")) {block([Present address: #a.present_address])}
      if a.at("corresponding",default:false) {block([Corresponding author])}
      for field in (a.at("address",default:""),a.at("email",default:""),if ipr and has(a.at("orcid",default:"")){if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid}}else{a.at("orcid",default:"")},a.at("phone",default:"")) {
        if has(field) {block(field)}
      }
    }
    for (i,u) in units.enumerate() {block([#super(str(i+1)) #u])}
    section("Present address details","present-address")
  }
  let keywords() = {
    if meta.keywords_list.len()>0 {block(width:100%,above:8.7pt,[Keywords: #meta.keywords_list.join("; ")])}
  }
  let short-title()=if has(g("short_title")){block([Short title: #g("short_title")])}
  let abstract-block() = {
    section("Abstract","abstract")
    keywords()
  }
  let legal-extra=(("Consultant or advisory role","consultant-role"),("Role of sponsor","sponsor-role"),("Employment or leadership","employment-leadership"),("Honorarium","honorarium"),("Patents","patents"),("Other remuneration","other-remuneration"),("Software availability","software-availability"),("Clinical trial registration","trial-registration"))
  let private() = {
    if cllt and has(s("ai-declaration")){heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak();s("ai-declaration");parbreak()}else{section("Acknowledgements","acknowledgements")}
    section("Author contributions","author-contributions")
    section("Funding","funding")
    section("Declaration of competing interests","conflicts")
    section("Ethics approval","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    section("Author note","author-note")
    if not cllt or mode=="review-copy" {section("Author biography","author-biography")}
    if not ipr{for (label,k) in legal-extra{section(label,k)}}
  }
  let public() = {
    if has(s("data-availability")){section("Data availability","data-availability")}
    else if named and has(s("data-availability-blind")){section("Data availability","data-availability-blind")}
    else if g("data_required",d:true) and not cllt and not ijld and not ipr{heading(numbering:none)[Data availability];[Data availability statement not provided.]}
    if not cllt and named and has(s("ai-declaration")){section("Declaration of generative AI use","ai-declaration")}else if not cllt or not named{section("Declaration of generative AI use","ai-declaration-blind")}
  }
  let legal()=if named{
    section("Acknowledgements","acknowledgements")
    for (label,k) in (("Research ethics","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Author contributions","author-contributions"),("Research funding","funding"),("Conflict of interest","conflicts"),("Data availability","data-availability"),("Declaration of generative AI use","ai-declaration")){
      if has(s(k)) or k in ("author-contributions","funding","conflicts","data-availability"){heading(numbering:none,label);s(k);parbreak()}
    }
    for (label,k) in legal-extra{section(label,k)}
  }
  let refs() = if has(s("bibliography")) or has(s("bib_manual")) {
    
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
    else {s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=cuts.at(i+1,default:pieces.len())
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20pt,below:8.7pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let notice(k,t) = if has(s(k)) {
    block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  }
  let ipr-legal()={
    let rows=(("Acknowledgments","acknowledgements"),("Research ethics","ethics"),("Informed consent","consent-participate"),("Author contributions (for double-anonymized journals: please use initials)","author-contributions"),("Use of Large Language Models, AI and Machine Learning Tools","ai-declaration"),("Conflict of interest","conflicts"),("Research funding","funding"),("Data availability","data-availability"),("Consultant or advisory role","consultant-role"),("Role of sponsor","sponsor-role"),("Employment or leadership","employment-leadership"),("Honorarium","honorarium"),("Patents","patents"),("Other remuneration","other-remuneration"),("Software availability","software-availability"),("Clinical trial registration","trial-registration"))
    let value(k)=if k=="ai-declaration" and not named{s("ai-declaration-blind")}else if k=="consent-participate"{[ #s(k) #s("consent-publication") ]}else if k=="author-contributions" and named and g("authorship_responsibility") in ("single","multiple"){
      if g("authorship_responsibility")=="single"{[The author has accepted responsibility for the entire content of this manuscript and approved its submission.]}else{[All authors have accepted responsibility for the entire content of this manuscript and approved its submission.]}
      if has(s(k)){parbreak();s(k)}
    }else{s(k)}
    set page(numbering:none)
    set text(font:("Arial",)+latin-sans,size:11pt)
    set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
    front-title(t:[Ethical and Legal Declarations]);front-title()
    let selected=rows.enumerate().filter(((i,(label,k)))=>has(value(k)) or (i > 0 and i < 8))
    table(columns:(28%,72%),stroke:.5pt,inset:5pt,align:top+left,table.header([*STATEMENT*],[*TEXT*]),..selected.map(((i,(label,k)))=>(strong(label),if has(value(k)){value(k)}else{[]})).flatten())
  }
  if mode=="title" {
    set par(spacing:8pt,leading:6pt)
    show heading: set block(above:12pt,below:6pt)
    front-title()
    short-title()
    if named {authors-block()}
    if ipr or has(g("word_count")) {block([Word count: #g("word_count")])}
    if ipr{
      block([Number of tables: #g("table_count")]);block([Number of figures: #g("figure_count")]);block([Supplementary material: #if has(s("supplement")) or has(s("supplementary")){[Yes]}else if g("supplement_status")=="yes"{[Yes]}else if g("supplement_status")=="no"{[No]}])
      if named{section("Author note","author-note");section("Author biography","author-biography");section("Acknowledgments","acknowledgements");section("Research funding","funding")}
    }else if named {if cllt{section("Author note","author-note")}else{private();section("Data availability","data-availability");section("Declaration of generative AI use","ai-declaration")}}
  }
  else if mode=="declarations"{if ipr{ipr-legal()}else{front-title(t:[Ethical and legal declarations]);front-title();if named{authors-block();legal()}}}
  else if mode=="biography"{front-title(t:[Author biographies]);front-title();if named{authors-block();section("Author biography","author-biography")}}
  else if mode=="cover" {front-title(t:[Cover letter]);front-title();if named {authors-block();s("cover-letter")}}
  else if mode=="supplement" {front-title(t:[Supplementary material]);front-title();s("supplement");s("supplementary");section("Supplementary captions","supplementary-caption");if has(s("supplement")) or has(s("supplementary")){refs()}}
  else {
    front-title()
    if named {authors-block()}
    abstract-block()
    s("body");s("figures");s("tables")
    if named {private()}
    public()
    appendix()
    refs()
    if has(g("word_count")) {block([Word count: #g("word_count")])}

    if mode=="review-copy" {
      section("Supplementary material","supplement");section("Supplementary material","supplementary");section("Supplementary captions","supplementary-caption")
      if named {section("Cover letter","cover-letter");if ipr{pagebreak(weak:true);ipr-legal()}}
    } else {
      if ("supplement","supplementary","supplementary-caption").any(k=>has(s(k))){block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic")[Supplementary material is submitted separately.])}
      notice("cover-letter",[The cover letter is a separate file.])
      if cllt and named{notice("author-biography",[Author biographies are supplied separately.])}
    }
  }
}
