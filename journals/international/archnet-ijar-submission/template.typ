#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy", "manuscript","cover-letter")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:12pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"italic",weight:"medium")
  show heading.where(level:3):set text(style:"italic",weight:"medium",size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(style:"italic",weight:"medium",size:10pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set footnote(numbering:"[1]")
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",t))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    for (i,a) in people.enumerate(){
      block(width:100%,sticky:true,[#strong(a.name)#if has(mark(a)){super(mark(a))}])
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    if has(g("corresponding_author")){block([*Corresponding author:* #g("corresponding_author")])}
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
      counter(math.equation).update(0)
      {
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let photo-plates()={
    counter(figure.where(kind:image)).update(0)
    show figure.where(kind:image):set figure(supplement:[Plate],numbering:"1")
    s("plates")
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(alt:none):set figure(alt:"Description not supplied.")
    show figure:f=>context{
      if (f.kind in (image,"photo-plate") and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let art-kind=if f.kind==image and number-text(f.supplement)=="Plate"{"photo-plate"}else{f.kind}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:art-kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert #f.supplement #n here.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here\]]))}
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
  let table-body(body)=context{
    let start=here()
    let tc=counter("arch-table-note")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<arch-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<arch-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if not artwork and rows.len()>0 {pagebreak(weak:true);heading(numbering:none,if kind==table{[Table legends]}else{[Figure legends]})}
    for (i,r) in rows.enumerate(){
      if artwork and i>0{pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;if artwork{table-body(r.body)}}else if artwork{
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
  let structured-abstract()={
    let fs=(([Purpose],"purpose"),([Design/methodology/approach],"design"),([Findings],"findings"),([Research limitations/implications],"research_implications"),([Practical implications],"practical_implications"),([Social implications],"social_implications"),([Originality/value],"originality"))
    let fields=fs.any(((l,k))=>has(g(k)))
    if fields or present("abstract"){heading(numbering:none)[Abstract]}
    if fields{
      for (l,k) in fs{if has(g(k)) or k in ("purpose","design","findings","originality"){block(width:100%,[#strong(l)#if has(g(k)){[ – #g(k)]}])}}
      if present("abstract"){block(width:100%,above:6pt,s("abstract"))}
    }else if present("abstract"){s("abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("article_classification")){block([*Paper type:* #g("article_classification")])}
  }
  let title-fields()={
    title()
    identity()
    if named{
      if mode in ("title","review-copy"){
        section("Acknowledgements","acknowledgements")
        if has(g("funding")){block([*Funding:* #g("funding")])}
        section("Author biographies","author-biography")
      }else if present("acknowledgements") or has(g("funding")) or present("author-biography"){
        notice("Acknowledgements, funding and biographies are supplied in the separate author details.","致谢、基金与简介另交。","致謝、基金與簡介另交。")
      }
      section("Conflict of interest","conflicts")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      if has(g("data_availability")){heading(numbering:none)[Data availability];g("data_availability")}
      section("AI use declaration","ai-declaration")
    }
  }
  let separate(k,en,zh,tw)=if present(k){notice(en,zh,tw)}
  let notes-counter=counter("emerald-endnote")
  show footnote.entry:e=>context{if mode not in ("figures","plates","tables") and not query(<emerald-note>).any(x=>x.value.origin==e.note.location()) and not query(<arch-table-note>).any(x=>x.value.loc==e.note.location()){e}}
  let body-notes(x)={
    show footnote:n=>context{
      notes-counter.step()
      context{
        let i=notes-counter.get().first()
        [#metadata((n:i,body:n.body,origin:n.location()))<emerald-note>#link(label("emerald-note-"+str(i)),super([\[#i\]]))]
      }
    }
    x
  }
  let notes()=context{
    let rows=query(<emerald-note>).map(x=>x.value)
    if rows.len()>0{
      heading(numbering:none)[Notes]
      for r in rows{block(width:100%,[#metadata(none)#label("emerald-note-"+str(r.n))#[\[#r.n\]] #r.body])}
    }
  }
  if mode=="title"{title-fields()}
  else if mode=="cover-letter"{
    title();identity()
    section("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})
  }
  else if mode in ("figures","tables","plates"){
    set footnote.entry(separator:none)
    title(t:if mode=="tables"{[Tables]}else if mode=="plates"{[Photographic plates]}else{[Figures and photographic plates]})
    capture({s("body");s("tables");s("figures");appendix();photo-plates()},source-only:true,tables:mode=="tables",images:mode in ("figures","plates"))
    if mode=="tables"{deferred(table,artwork:true)}else{if mode=="figures"{deferred(image,artwork:true)};deferred("photo-plate",artwork:true)}
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplement");refs()}
  else{
    title();if named{identity()}
    structured-abstract()
    body-notes(capture({s("body");s("tables");s("figures");appendix();photo-plates()},tables:true,images:false))
    if named{
      if mode in ("title","review-copy"){
        section("Acknowledgements","acknowledgements")
        if has(g("funding")){block([*Funding:* #g("funding")])}
        section("Author biographies","author-biography")
      }else if present("acknowledgements") or has(g("funding")) or present("author-biography"){
        notice("Acknowledgements, funding and biographies are supplied in the separate author details.","致谢、基金与简介另交。","致謝、基金與簡介另交。")
      }
      section("Conflict of interest","conflicts")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("AI use declaration","ai-declaration")
    }else{
      section("Ethics approval","anonymous-ethics")
      section("Consent to participate","anonymous-consent")
      section("AI use declaration","anonymous-ai-declaration")
    }
    let data=if named{g("data_availability")}else{g("anonymous_data_availability")}
    if has(data){heading(numbering:none)[Data availability];data}
    notes();section("Additional notes","notes")
    refs()
    if mode=="review-copy"{deferred(table,artwork:true);section("Supplementary material","supplement");section("Cover letter",if named{"cover-letter"}else{"cover-letter-blind"})}
    else if present(if named{"cover-letter"}else{"cover-letter-blind"}){notice("The cover letter is supplied separately.","投稿信另行提交。","投稿信另行提交。")}
    if mode!="review-copy" and present("supplement"){notice("Supplementary material is supplied separately.","补充材料另行提交。","補充資料另行提交。")}
  }
}
