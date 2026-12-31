#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","cover","biography")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:false),leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:5).or(heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set heading(numbering:none,outlined:false,bookmarked:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:8.7pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let letter-notes=g("table_note_style",d:"number")=="letter"
  show footnote.entry:e=>context if not letter-notes or not query(<eup-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("eup-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<eup-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<eup-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:if letter-notes{oni-figures.with(layout:p=>if p.kind==table{
    if p.number!=none{block(width:100%,sticky:true,[\[Place #p.number near here\]])}
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}else{oni-figures}
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:8.7pt,sticky:true,align(center,strong(t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,[#strong(a.name)#if units.len()>0{linebreak();units.join("; ")}#if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}])
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false){
        block([*Correspondence:* #a.name#for v in (a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")){if has(v){linebreak();v}}])
      } else {
        let details=(a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")).filter(has)
        if details.len()>0{block([#strong[Contact details:]#for v in details{linebreak();v}])}
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.map(lower).join("; ")])}
  let abstract()={
    section("Abstract","abstract")
    section("Translated abstract","translated-abstract")
    keywords()
    section("Translated keywords","translated-keywords");section("Highlights","highlights")
  }
  let decl-empty(k)={
    if k=="ethics" and g("ethics_status")=="not-required"{[Ethical approval was not required for this study.]}
    else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
    else if k=="funding" and g("funding_status")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]}
    else{[]}
  }
  let declarations()={
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability").any(present){heading(numbering:none)[Statements and Declarations]}
    for (label,key) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      if present(key) or has(decl-empty(key)){heading(level:2,numbering:none,label)}
      if present(key){s(key)}else{decl-empty(key)}
      parbreak()
    }
    section("AI use disclosure","ai-declaration")
  }
  let safe-statements()={
    for (label,key) in (("Ethical considerations","anonymous-ethics"),("Consent to participate","anonymous-consent"),("Consent for publication","anonymous-consent-publication"),("Data availability","anonymous-data-availability"),("AI use disclosure","anonymous-ai-declaration")){section(label,key)}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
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
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:8.7pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let descriptions=graphic-alt(original).filter(has)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[Table #n is supplied separately.]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Figure #n is supplied separately.]))}
        }
      }else if not source-only{f}else{pdf.artifact([])}
    }
    if tables or source-only{
      show table:t=>{
        if tables{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>])}
        if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Table supplied separately.]))}
      }
      if source-only{
        show text:none
        show raw:none
        show image:_=>pdf.artifact([])
        set heading(bookmarked:false)
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        set math.equation(alt:"Equation")
        show math.equation:_=>pdf.artifact([])
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        body
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if (kind==table and (mode!="tables" or i>0)) or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;if letter-notes{table-body(r.body)}else{r.body}}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:if has(r.alt){r.alt}else{"Figure"})
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let statement(k,label)=if present(k){block(width:100%,[#strong(label) #s(k)])}
  let methods-statements()={statement(if named{"ethics"}else{"ethics-blind"},[Research ethics:]);statement(if named{"consent-participate"}else{"consent-blind"},[Informed consent:]);statement(if named{"ai-methods"}else{"ai-methods-blind"},[AI use disclosure:])}
  let body-flow()={
    set heading(numbering:"1.1")
    let body=s("body")
    if body!=none{
      let pieces=body.at("children",default:(body,));let headings=pieces.enumerate().filter(((i,p))=>p.func()==heading)
      let at=headings.find(((i,p))=>("methods","method","materials and methods","research methods","methodology","research design and methods").contains(lower(number-text(p.body))))
      if at==none{body;methods-statements()}else{
        let depth=at.last().depth;let cut=headings.find(((i,p))=>i>at.first() and p.depth<=depth)
        let stop=if cut==none{pieces.len()}else{cut.first()}
        pieces.slice(0,stop).join();methods-statements();pieces.slice(stop).join()
      }
    }else{methods-statements()}
  }
  let main-text()={body-flow();s("figures");s("tables");appendix()}
  if mode=="title"{title();if has(g("short_title")){block([Running title: #g("short_title")])};identity();if named{for (label,k) in (("Word count","word_count"),("Number of tables","table_count"),("Number of figures","figure_count"),("Supplementary material","supplement_status")){if has(g(k)){block([#label: #g(k)])}};declarations();section("Author note","author-note")}}
  else if mode=="response"{title(t:[Response to reviewers]);s("revision-letter")}
  else if mode=="cover"{title(t:[Cover letter]);title();identity();s("cover-letter")}
  else if mode=="biography"{title(t:[Author biographies]);if named{section("Biographical notes","author-biography");for a in people{if has(a.at("email",default:"")){block([#a.name: #a.email])}}}}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and (not letter-notes or not query(<eup-table-note>).any(m=>m.value.loc==e.note.location())){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture(main-text(),source-only:true,tables:mode=="tables",images:mode!="tables")
    if mode=="tables"{deferred(table)}else{deferred(image,artwork:mode=="figures");context{if mode=="legends" and query(<submission-art>).any(m=>m.value.kind==image){if present("figure-legends"){s("figure-legends")}}else{section("Figure legends","figure-legends")}}}
  }
  else if mode=="data-readme"{title(t:[Replication README]);s("replication-readme")}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");refs()}
  else{
    title()
    if named{identity()}
    abstract()
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    let separate = mode=="manuscript"
    if separate{
      capture(main-text(),tables:false,images:true)
      context{if query(<submission-art>).len()>0{notice("Figures indicated above are supplied as separate image files.", "上述图表按投稿要求分别另交。", "上述圖表依投稿要求分別另交。")}}
    }else{main-text()}
    if named and mode!="review-copy"{section("Data availability","data-availability")}else if not named{let safe-data=("anonymous-data-availability","data-availability-blind").map(s).filter(has);if safe-data.len()>0{heading(numbering:none)[Data availability];safe-data.join(parbreak())}}
    if not named{let safe=("anonymous-ai-declaration","ai-declaration-blind").map(s).filter(has);if safe.len()>0{heading(numbering:none)[Additional AI disclosure];safe.join(parbreak())}}
    if mode=="manuscript" and named and present("ai-declaration"){block([Additional AI disclosure accompanies the separate title page.])}
    if mode=="review-copy" and named{declarations();section("Author biography","author-biography");section("Author note","author-note");section("Cover letter","cover-letter");section("Revision response","revision-letter")}
    if mode=="manuscript" and named and ("acknowledgements","author-contributions","ethics","consent-participate","consent-publication","conflicts","funding","data-availability","author-biography").any(present){
      notice("Author declarations and acknowledgments are provided on the separate title page.","声明和致谢另交。","聲明與致謝另交。")
    }
    section("Abbreviations","abbreviations");section("Notes","notes");section("Media captions","media-captions")
    refs()
    if separate{deferred(image);context{if query(<submission-art>).any(m=>m.value.kind==image){if present("figure-legends"){s("figure-legends")}}else{section("Figure legends","figure-legends")}}}else{section("Figure legends","figure-legends")}
    if present("replication-readme"){
      if mode=="review-copy"{section("Replication README","replication-readme")}else{notice("The replication README is supplied separately.","数据复制说明另交。","資料重製說明另交。")}
    }
    if present("supplement"){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately.","补充材料另交。","補充資料另交。")}
    }
  }
}
