#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy","cover", "manuscript", "revised")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1.25in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,[#strong(a.name)#if has(mark(a)){super(mark(a))}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    section("Correspondence","contact-details")
    section("Present address","present-address")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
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
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — select Separate figures and tables to export it\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — select Separate figures and tables to export the original image.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — select Separate figures and tables to export it\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if not artwork and rows.len()>0 {pagebreak(weak:true);heading(numbering:none,if kind==table{[Table legends]}else{[Figure legends]})}
    for (i,r) in rows.enumerate(){
      if artwork and (kind==table or i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;if artwork{r.body}}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n)
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if kind!=table or artwork{
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
    }
  }
  let title-fields()={
    title()
    identity()
    if named{
      
      if has(g("word_count")){block([*Word count:* #g("word_count")])}
      section("Author note","author-note")
      section("Acknowledgments","acknowledgements")
      if present("conflicts"){section("Declaration of competing interests","conflicts")}else if meta.at("conflict_status",default:"unspecified")=="none"{heading(numbering:none)[Declaration of competing interests];[The authors declare no competing interests.]}
      section("Funding","funding")
      section("Author contributions (CRediT)","author-contributions")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Data availability","data-availability")
      section("AI use declaration","ai-declaration")
    }
  }
  let separate(k,en,zh,tw)=if present(k){notice(en,zh,tw)}
  let decl(k,source)={
    if present(source){s(source)}
    else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
  }
  let backmatter()={
    let key(k,a)=if named and present(k){k}else{a}
    section("Preregistration statement",key("preregistration","anonymous-preregistration"))
    section("Code, materials, and data availability statement",key("data-availability","anonymous-data-availability"))
    section("Institutional review",key("ethics","anonymous-ethics"))
    section("Participant consent",key("consent-participate","anonymous-consent"))
    if named{section("Consent for publication","consent-publication")}
    section("Acknowledgements",key("acknowledgements","anonymous-acknowledgements"))
    let conflict=decl("conflicts",key("conflicts","anonymous-conflicts"))
    if conflict not in (none,[],[ ],""){heading(numbering:none)[Declaration of conflicting interests];conflict}
    section("Declaration of generative AI use",key("ai-declaration","anonymous-ai-declaration"))
  }
  if mode=="title"{title();identity();section("Author note","author-note");section("Funding","funding");section("Author contributions","author-contributions")}
  else if mode=="cover"{
    title(t:[Cover letter to the Editor-in-Chief]);title();identity();s("cover-letter")
    section("Approval of all authors","cover-approval")
    section("Originality and exclusive submission","cover-originality")
    section("Suitability for publication","cover-fit")
    section("Recommended reviewers","recommended-reviewers")
  }
  else if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    title(t:[Figures and tables])
    capture({s("body");s("figures");s("tables")},source-only:true,tables:true)
    deferred(image,artwork:true);deferred(table,artwork:true)
  }
  else if mode=="supplement"{title(t:[Online supplement]);title();s("supplement");appendix();refs()}
  else{
    title()
    if named{identity()}
    section("Abstract","abstract")
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if mode=="revised"{capture({s("body");s("tables");s("figures")})}
    else{s("body");s("tables");s("figures")}
    backmatter()
    refs()
    if mode=="revised"{deferred(image)}
    if mode=="review-copy"{appendix();section("Online supplement","supplement")}
    else if present("appendix") or present("supplement"){notice("Select Separate supplementary material to export the online supplement.","请选独立补充材料导出在线补材。","請選獨立補充資料匯出線上補材。")}
  }
}
