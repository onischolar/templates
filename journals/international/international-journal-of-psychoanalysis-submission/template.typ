#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"") = meta.at(k,default:d)
  let s(k) = slots.at(k,default:none)
  let has(x) = x not in (none, [], [ ], "")
  let available(k) = has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=selected-file

  let named = not meta.is_blind
  let authors = if named { meta.at("authors",default:()) } else { () }
  let title = g("title")
  let affiliations(a) = a.at("affiliation_list",default:()).map(u => if has(u.at("name_en",default:"")) {u.name_en} else { u.at("name",default:"") }).filter(has).dedup()
  let all-aff = authors.map(affiliations).flatten().dedup()
  set document(title:title,author:if mode in ("review-copy","manuscript"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let review-leading=15.6pt
  let section-gap=calc.max(6pt,review-leading)
  set par(first-line-indent:(amount:.5in,all:true),leading:review-leading,spacing:review-leading,justify:false)
  set heading(numbering:none)
  show heading: set par(first-line-indent:0pt, justify:false,leading:10pt)
  show heading: set block(width:100%,above:24pt,below:section-gap,sticky:true)
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",size:12pt)
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:12pt)
  show heading.where(level:4):set text(weight:"regular",size:12pt)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:8pt)
  show figure.caption: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  show figure.caption: set block(width:100%,below:4pt)
  show figure.where(kind:table): set figure.caption(position:top)
  set table(align:left+top,inset:(x:4pt,y:4pt),fill:none)
  show table.cell: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show table: set text(size:12pt)
  set footnote.entry(separator:none)
  show footnote.entry: set text(size:12pt)
  show footnote.entry: set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show raw.where(block:true): oni-raw-block
  show footnote.entry:e=>context {if not query(<harvard-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("harvard-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<harvard-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<harvard-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(5pt,weak:true)}
    table-body(p.body)
    if not p.above{v(5pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let first-title(t:title) = {
    if has(t) { block(width:100%,below:section-gap,sticky:true,align(center,strong(t))) }
  }
  let section(t,k) = {
    if available(k) { heading(numbering:none,t); s(k); parbreak() }
  }
  let abstract()={
    let native=meta.lang_code!="en"
    if native and available("abstract-en"){
      {set text(lang:"en");section("Abstract","abstract-en")}
    }
    if available("abstract"){
      let native-title=(fr:[Résumé],de:[Zusammenfassung],es:[Resumen],it:[Riassunto],pt:[Resumo]).at(meta.lang_code,default:[Abstract])
      section(if native{native-title}else{[Abstract]},"abstract")
    }
    if not native and available("abstract-en"){{set text(lang:"en");section("Abstract (English)","abstract-en")}}
    if meta.keywords_list.len()>0{block(width:100%,[#emph[Keywords:] #meta.keywords_list.join("; ")])}
    if available("abstract-long-en"){{set text(lang:"en");section("Extended English abstract","abstract-long-en")}}
    for (key,lang,title) in (("abstract-fr","fr",[Résumé]),("abstract-de","de",[Zusammenfassung]),("abstract-es","es",[Resumen]),("abstract-it","it",[Riassunto]),("abstract-pt","pt",[Resumo])){
      if available(key){{set text(lang:lang);section(title,key)}}
    }
  }
  let ident() = {
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if authors.len()>0 {
      block(width:100%,authors.map(a => [#a.name#if affiliations(a).len()>0 {super(affiliations(a).map(u=>numbering("a",all-aff.position(v=>v==u)+1)).join(","))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}]).join([, ]))
      for (i,a) in all-aff.enumerate() {block([#super(numbering("a",i+1)) #a])}
      for a in authors.filter(a=>has(a.at("email",default:"")) or a.at("corresponding",default:false)) {
        block([#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#if has(a.at("email",default:"")){[: #a.email]}])
        if has(a.at("address",default:"")){block(a.address)}
      }
    }
    if has(g("correspondence_address")){block([Correspondence address: #g("correspondence_address")])}
    section("Contact details","contact-details")
    section("Author note","author-note")
    section("Group authorship","group-authorship")
    let kind=g("article_type",d:"article")
    let label=(article:"Original article",research:"Research article",film:"Film essay",brief:"Brief communication",letter:"Letter").at(kind,default:"Original article")
    block([Article type: #label])
  }
  let ai-statement()={
    let keys=if meta.is_blind{("ai-declaration-blind",)}else{("ai-declaration","ai-declaration-blind")}
    let declarations=keys.map(s).filter(x=>x not in (none,"",[],[ ]))
    if declarations.len()>0{
      heading(numbering:none)[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]
      declarations.first();parbreak()
    }
  }
  let refs() = {
    if available("bibliography") or available("bib_manual") {
      pagebreak(weak:true)
      heading(numbering:none)[References]
      if available("bibliography") {
        render-bib(s("bibliography"),size:12pt,leading:review-leading,entry-spacing:review-leading)
      } else { s("bib_manual") }
    }
  }
  let acknowledgements()=section("Acknowledgments","acknowledgements")
  let private() = {
    section("CRediT authorship contribution statement","author-contributions")
    section("Ethical considerations","ethics")
    section("Consent to participate","consent-participate")
    section("Consent for publication","consent-publication")
    if available("conflicts"){section("Disclosure statement","conflicts")}
    else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Disclosure statement];[The authors declare no competing interests.]}
    section("Funding","funding")
    section("Data availability","data-availability")
  }
  set heading(numbering:none)
  let appendix() = {
    let material=s("appendix")
    if not has(material) {return}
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
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1): h=>block(width:100%,above:24pt,below:section-gap,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0 {heading(level:1,[Appendix])}
        pieces.slice(start,end).join()
      }
    }
  }
  let suppl() = {
    first-title(t:[Supplementary material])
    first-title()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
  }
  let capture(body)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<artwork-export>])
      }
    }
    show table:t=>none
    show figure.where(kind:table):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false)=context{
    for (i,x) in query(<artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,[#x.supplement #x.n. #if x.title!=none{x.title}])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let figures-only(body)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      block(width:100%,breakable:true,{
        if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
        else if f.caption!=none{block(width:100%,sticky:true,f.caption)}
        text(style:"italic",[Figure supplied as a separate artwork file.])
      })
    }
    body
  }
  if mode=="title"{first-title();if named{ident()}}
  else if mode=="cover"{first-title(t:[Cover letter]);if named{ident();if has(g("patient_privacy_method")){heading(numbering:none)[Patient privacy];g("patient_privacy_method");parbreak()};section("Cover letter","cover-letter")}}
  else if mode in ("figures","captions"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{section("Additional figure captions","figure-legends")}
    capture({s("body");s("tables");s("figures");appendix()})
    artwork(legends:mode=="captions")
  }
  else if mode=="supplement" {suppl();if available("supplement") or available("appendix"){refs()}}
  else {
    first-title()
    if named{ident()}
    let any-abstract=("abstract","abstract-en","abstract-long-en","abstract-fr","abstract-de","abstract-es","abstract-it","abstract-pt").any(available)
    abstract()
    if any-abstract and available("body"){pagebreak(weak:true)}
    let manuscript()={s("body");s("tables");s("figures");appendix()}
    if mode=="manuscript"{figures-only(manuscript())}else{manuscript()}
    section("Additional figure captions","figure-legends")
    if not named or not available("data-availability"){section("Data availability","data-availability-blind")}
    if named{private()}else if available("conflicts-blind"){section("Disclosure statement","conflicts-blind")}else if g("conflict_status",d:"unspecified")=="none"{heading(numbering:none)[Disclosure statement];[The authors report no competing interests.];parbreak()}
    if has(g("patient_disclaimer")) or g("article_type",d:"article") in ("article","research") and available("body") or g("anonymization_confirmed",d:false){heading(numbering:none)[Anonymization disclaimer];if has(g("patient_disclaimer")){g("patient_disclaimer");parbreak()}else if g("anonymization_confirmed",d:false){[Potentially personally identifying information presented in this article that relates directly or indirectly to an individual, or individuals, has been changed to disguise and safeguard the confidentiality, privacy and data protection rights of those concerned, in accordance with the journal’s anonymization policy.];parbreak()}}
    ai-statement()
    if named{acknowledgements()}
    refs()
    if mode=="review-copy"{if available("supplement"){pagebreak(weak:true);suppl()};if named{if has(g("patient_privacy_method")){heading(numbering:none)[Patient privacy (cover letter)];g("patient_privacy_method");parbreak()};section("Cover letter","cover-letter")}}
  }
  // Non-empty sections left out of a submission variant must remain findable.
  let omitted-slot(k)=slots.at(k,default:none) not in (none,"",[],[ ])
  let omission-notice(c)=block(width:100%,above:6pt,below:6pt,text(size:.85em,style:"italic",c))
  if meta.at("document_part",default:"manuscript")=="manuscript" {
    let lang=meta.at("lang",default:"en-US")
    let localized(en,zh,tw)=if lang in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}
    if omitted-slot("supplement") {omission-notice(localized("Supplementary material is submitted separately.","补充材料另行提交。","補充資料另行提交。"))}
    if named and (omitted-slot("cover-letter") or has(g("patient_privacy_method"))){omission-notice([The cover letter, including the patient privacy method, is supplied separately.])}
  }
}
