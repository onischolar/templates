#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","cover","biography","accepted","response")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:if mode in ("figures","tables","legends"){none}else{"1"},number-align:bottom+right,header:if mode in ("figures","tables","legends"){none}else{let rt=if has(g("short_title")){g("short_title")}else{meta.title};align(right,upper(rt.slice(0,calc.min(50,rt.len()))))})
  set text(font:("Times New Roman",)+latin-serif,hyphenate:false,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5cm,all:false),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:23.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set heading(numbering:none,outlined:false,bookmarked:false)
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set heading(numbering:none,outlined:false,bookmarked:false)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let letter-notes=true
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
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:3pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})}else{oni-figures}
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(left,if mode=="accepted"{pad(left:1in,text(size:16pt,weight:"bold",t))}else{strong(t)}))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[REFERENCES]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    for a in people{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,sticky:true,[#text(size:if mode=="accepted"{14pt}else{12pt},weight:"bold",a.name)#if units.len()>0{linebreak();units.join("; ")}#if has(a.at("orcid",default:"")){linebreak();[ORCID: #a.orcid]}])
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
  let keywords()=if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  let abstract()={
    section("ABSTRACT","abstract")
    let trial=if named{"trial-registration"}else{"trial-registration-blind"};if present(trial){section("Trial registration",trial)}
    section("Translated abstract","translated-abstract")
    keywords()
    section("Translated keywords","translated-keywords")
    section("Highlights","highlights")
  }
  let decl-empty(k)={
    if k=="ethics" and g("ethics_status")=="not-required"{[Ethical approval was not required for this study.]}
    else if k=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
    else if k=="funding" and g("funding_status")=="none"{[The author(s) received no financial support for the research, authorship, and/or publication of this article.]}
    else{[]}
  }
  let declarations()={
    if mode in ("accepted","review-copy"){section("Author note","author-note");section("Acknowledgments","acknowledgements")}
    section("Author contributions","author-contributions")
    if ("ethics","consent-participate","consent-publication","conflicts","funding","data-availability").any(k=>present(k) or has(decl-empty(k))){heading(numbering:none)[Statements and Declarations]}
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
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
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
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[TABLE #n ABOUT HERE]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[FIGURE #n ABOUT HERE]))}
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
  let deferred(kind, artwork:false,captions-only:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==table and captions-only and rows.len()>0{heading(numbering:none)[Table captions]}
    if kind==image and not artwork and rows.len()>0 {if mode!="legends"{pagebreak(weak:true)};heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if not captions-only and ((kind==table and (mode!="tables" or i>0)) or (artwork and i>0)){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;if not captions-only{if letter-notes{table-body(r.body)}else{r.body}}}else if artwork{
        {
          if r.n!=none{block([Figure #r.n])};r.body
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let main-text()={{set heading(numbering:"1.1");s("body")};s("figures");s("tables");[]}
  if mode=="title"{title();identity();if named{if has(g("word_count")){block([*Word count:* #g("word_count")])};declarations();section("Author biography","author-biography")}}
  else if mode=="cover"{title(t:[Cover letter]);title();identity();s("cover-letter")}
  else if mode=="biography"{title(t:[Bionote]);if named{identity();section("Biographical notes","author-biography")}}
  else if mode in ("figures","tables","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and (not letter-notes or not query(<eup-table-note>).any(m=>m.value.loc==e.note.location())){e}}
    if mode!="legends"{title(t:if mode=="tables"{[Separate tables]}else{[Separate artwork]})}
    capture(main-text(),source-only:true,tables:mode in ("tables","legends"),images:mode!="tables")
    if mode=="tables"{deferred(table)}else if mode=="legends"{deferred(table,captions-only:true);deferred(image);section("Additional figure legends","figure-legends");section("Additional table legends","table-legends")}else{deferred(image,artwork:true)}
  }
  else if mode=="data-readme"{title(t:[Replication README]);s("replication-readme")}
  else if mode=="appendix"{title(t:[APPENDICES]);appendix()}
  else if mode=="response"{title(t:[Response to reviewers]);if named{s("response-to-reviewers")}}
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");refs()}
  else{
    title()
    if named{if mode=="accepted"{pad(left:1in,identity())}else{identity()}}
    if mode=="accepted"{pad(left:1in,abstract())}else{abstract()}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
    let separate = mode in ("manuscript","accepted")
    if separate{
      capture(main-text(),tables:true,images:true)
      context{if query(<submission-art>).len()>0{notice("Figures and tables indicated above are supplied in separate artwork and table files.", "上述图表按投稿要求分别另交。", "上述圖表依投稿要求分別另交。")}}
    }else{main-text()}
    if not named{safe-statements();section("Additional AI disclosure","ai-declaration-blind");if mode in ("accepted","review-copy"){section("Funding statement","funding-blind");section("Acknowledgements","acknowledgements-blind")}}
    if mode=="accepted" and named{declarations()}
    if mode=="manuscript" and named{section("AI use disclosure","ai-declaration")}
    if mode=="review-copy" and named{declarations();section("Author biography","author-biography");section("Cover letter","cover-letter");section("Response to reviewers","response-to-reviewers")}
    if mode=="manuscript" and named and ("acknowledgements","author-contributions","ethics","consent-participate","consent-publication","conflicts","funding","data-availability","author-biography").any(present){
      notice("Author declarations are supplied with the separate bionote. Acknowledgements are retained for the final revised manuscript.","声明和致谢另交。","聲明與致謝另交。")
    }
    section("NOTES","notes");refs()
    if mode=="review-copy"{appendix()}else if present("appendix"){block([Appendices are supplied separately.]);capture(appendix(),source-only:true,tables:true,images:true)}
    if present("replication-readme"){
      if mode=="review-copy"{section("Replication README","replication-readme")}else{notice("The replication README is supplied separately.","数据复制说明另交。","資料重製說明另交。")}
    }
    if present("supplement"){
      if mode=="review-copy"{section("Supplementary material","supplement")}
      else{notice("Supplementary material is submitted separately.","补充材料另交。","補充資料另交。")}
    }
  }
}
