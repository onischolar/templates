#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let available(k)=has(s(k))
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let authors=if meta.is_blind{()}else{meta.authors}
  let describe-a(a)={
    strong(a.name)
    for field in (aff(a),a.at("address",default:""),a.at("email",default:"")){if has(field){linebreak();field}}
    if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}
    if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}
  }
  let section(c,k)={
    if available(k){heading(numbering:none,c);s(k);parbreak()}
  }
  let refs(lead:12pt,gap:12pt)={
    if available("bibliography"){
      pagebreak(weak:true)
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:12pt,leading:lead,entry-spacing:gap)
    }
  }
  let first-title(..args)={
    let c=args.pos().first(default:meta.title)
    if has(c){block(width:100%,above:0pt,below:12pt,sticky:true,align(center,strong(c)))}
  }
  let flow(x,levels:())={
    if has(x){if levels.len()>0{oni-run-in-headings(x,levels:levels)}else{x}}
  }
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,numbering:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:set block(width:100%,below:4pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show table:set text(size:11pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show raw.where(block:true):oni-raw-block

  let named-manuscript=false

  let mode = g("document_part",d:"manuscript")
  let yale=g("journal",d:"harvard")=="yale"
  let named = not meta.is_blind and (mode in ("title", "review-copy", "accepted", "manuscript",) or named-manuscript)
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:if named{authors.map(a=>a.name)}else{()})
  set page(numbering:"1",number-align:if yale{bottom+right}else{top+right})
  let ident()={
    set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
    for a in authors{
      describe-a(a)
      if a.at("corresponding",default:false){linebreak();[Corresponding author]}
      parbreak()
    }
    if g("short_title")!=""{[Short title: #g("short_title")];parbreak()}
    if g("word_count")!=""{[Word count: #g("word_count")];parbreak()}
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Author biographies","biography")
  }
  let private()={
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Competing interests","conflicts")
    section("Author contributions","author-contributions")
  }
  let public()={
    if named{
      section("Ethics statement","ethics")
      section("Data availability","data-availability")
    }else{
      section("Ethics statement","ethics-blind")
      section("Data availability","data-availability-blind")
    }
  }
  let abstract()={
    if available("abstract"){section("Abstract","abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  }
  let suppl()={
    first-title([Supplementary material])
    if named {for a in authors{block(a.name)}}
    first-title()
    if available("supplement") {s("supplement");parbreak()}

    if available("appendix"){section("Appendix","appendix")}
  }

  let disclosures()={
    first-title()
    first-title([DISCLOSURES])
    if not meta.is_blind{
      section("Conflict of interest","conflicts")
      section("Funding","funding")
      section("Data disclosure","data-availability")
      section("Institutional Review Board approval","ethics")
      section("AI use disclosure","ai-disclosure")
      section("AI use statement","ai-declaration")
    }else{
      section("Data disclosure","data-availability-blind")
      section("Institutional Review Board approval","ethics-blind")
    }
  }
  let disclosure-data=if meta.is_blind{("data-availability-blind","ethics-blind")}else{("conflicts","funding","data-availability","ethics","ai-disclosure","ai-declaration")}
  if mode=="disclosures"{disclosures()}
  else if mode=="title"{first-title();if named{ident();if not yale{private();section("Ethics statement","ethics");section("Data availability","data-availability")}}}
  else if mode=="supplement"{suppl()}
  else if mode=="ai"{
    first-title([AI use disclosure])
    first-title()
    if available("ai-disclosure"){s("ai-disclosure");parbreak()}
    if available("ai-declaration"){s("ai-declaration");parbreak()}
  }
  else {
    first-title()
    if named{ident();if yale{section("Acknowledgments","acknowledgements");section("Author contributions","author-contributions")}else{private()};if available("body") and (authors.len()>0 or available("author-note") or available("acknowledgements") or available("biography") or available("funding")){pagebreak(weak:true);first-title()}}
    abstract()
    flow(s("body"))
    if not yale{public()}
    if mode=="review-copy" and not yale{
      section("AI use disclosure","ai-disclosure")
      section("AI use statement","ai-declaration")
    }else if not yale and (available("ai-disclosure") or available("ai-declaration")){
      block(width:100%,above:6pt,below:6pt,text(style:"italic",if meta.at("lang",default:"") in ("zh-TW","zh-HK","zh-Hant"){
        [AI 使用聲明另交。]
      }else if meta.lang_code=="zh"{
        [AI 使用声明另交。]
      }else{
        [The AI-use disclosure is supplied separately.]
      }))
    }

    if available("bib_manual"){heading(numbering:none)[Additional references];s("bib_manual")}
    if available("appendix"){pagebreak(weak:true);section("Appendix","appendix")}
    if mode=="review-copy"{section("Supplementary material","supplement")}
    if yale and disclosure-data.any(available){
      if mode=="review-copy"{pagebreak(weak:true);disclosures()}
      else{block(width:100%,above:6pt,below:6pt,text(style:"italic",[Required disclosures are supplied in a separate document.]))}
    }
  }

  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    if omitted-slot("supplement") {omission-notice("Supplementary material is not included in this main export.")}
  }
}
