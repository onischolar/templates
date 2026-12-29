#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("title","review-copy","manuscript","cover","author-details")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:25mm,numbering:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:12pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:18pt,below:8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"italic",weight:"medium")
  show heading.where(level:3):set text(style:"italic",weight:"medium",size:11pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(style:"italic",weight:"medium",size:10pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(numbering:"1")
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
      if has(a.at("present_address",default:"")){block([*Present address:* #a.name — #a.present_address])}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    
    section("Correspondence","contact-details")
    if present("present-address"){block([*Present address:* #s("present-address")])}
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
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:23.6pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here — #{if mode=="review-copy"{[see the tables after References]}else{[supplied in the separate table file]}}\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Insert Figure #n here — select Separate figures to export it.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here — #{if mode=="review-copy"{[see the tables after References]}else{[supplied in the separate table file]}}\]]))}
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
        place(top+left,pdf.artifact(hide(body)))
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if not artwork and rows.len()>0 {pagebreak(weak:true);heading(numbering:none,if kind==table{[Table legends]}else{[Figure legends]})}
    for (i,r) in rows.enumerate(){
      if artwork and (i>0 or mode=="review-copy"){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:8pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{
        caption
        if artwork{
          {
            show footnote:f=>context{
              let n=counter(footnote).at(f.location()).first()
              pdf.artifact([#metadata(f.location())<rausp-art-note>])
              pdf.artifact([#metadata((i:i,n:n,body:f.body))<rausp-table-note>])
              super([#n])
            }
            block(width:100%,breakable:true,align(left,r.body))
          }
          context for m in query(<rausp-table-note>).map(x=>x.value).filter(v=>v.i==i){
            block(width:100%,text(size:10pt)[#super(str(m.n)) #m.body])
          }
        }
      }else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n,alt:r.alt)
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
    let fs=(([Objective],"purpose"),([Design/methodology/approach],"design"),([Findings],"findings"),([Research implications],"research_implications"),([Practical implications],"practical_implications"),([Social implications],"social_implications"),([Originality/value],"originality"))
    heading(numbering:none)[Abstract]
    if true{
      for (l,k) in fs{block(width:100%,[#strong(l) – #if has(g(k)){g(k)}else{[Not provided.] }])}
      if present("abstract"){notice("Additional abstract text: incorporate it into the structured fields before submission.","请将以下摘要文字并入结构式摘要栏目后投稿。","請將以下摘要文字併入結構式摘要欄目後投稿。");s("abstract")}
    }else if present("abstract"){s("abstract")}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("article_classification")){block([*Paper type:* #g("article_classification")])}
  }
  let title-fields()={
    title()
    identity()
    if named{
      if mode=="review-copy"{
        section("Acknowledgements","acknowledgements")
        section("Author biographies","author-biography")
      section("Author biography","author-bio")
        section("Author contributions","author-contributions")
      }else if present("acknowledgements") or present("author-biography") or present("author-bio") or present("author-contributions"){
        notice("Acknowledgements, biographies and contribution details are supplied in a separate author details file.","致谢、简介与作者贡献另交作者资料文件。","致謝、簡介與作者貢獻另交作者資料文件。")
      }
      section("Funding","funding")
      section("Conflict of interest","competing-interests")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Data availability","data-availability")
      section("AI use declaration","ai-use")
    }
  }
  let separate(k,en,zh,tw)=if present(k){notice(en,zh,tw)}
  let notes-counter=counter("emerald-endnote")
  show footnote.entry:e=>context{if not query(<emerald-note>).any(x=>x.value.origin==e.note.location()) and not query(<rausp-art-note>).any(x=>x.value==e.note.location()){e}}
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
  if mode=="title"{title-fields();}
  else if mode=="author-details"{
    title();identity()
    if named{
      section("Acknowledgements","acknowledgements")
      section("Author biographies","author-biography")
      section("Author biography","author-bio")
      section("Author contributions","author-contributions")
    }
  }
  else if mode=="cover"{title();identity();section("Cover letter","cover-letter");section("Funding","funding");section("Author contributions","author-contributions")}
  else if mode in ("figures","tables"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()) and not query(<rausp-art-note>).any(m=>m.value==e.note.location()){e}}
    title(t:if mode=="tables"{[Tables]}else{[Figures]})
    capture({s("body");s("tables");s("figures");appendix()},source-only:true,tables:mode=="tables",images:mode=="figures")
    deferred(if mode=="tables"{table}else{image},artwork:true)
  }
  else if mode=="supplement"{title(t:[Supplementary material]);s("supplementary");refs()}
  else{
    title();if named{identity()}
    structured-abstract()
    body-notes(capture({s("body");s("tables");s("figures");appendix()},tables:true,images:false))
    if named{
      if mode=="review-copy"{
        section("Acknowledgements","acknowledgements")
        section("Author biographies","author-biography")
      section("Author biography","author-bio")
        section("Author contributions","author-contributions")
      }else if present("acknowledgements") or present("author-biography") or present("author-bio") or present("author-contributions"){
        notice("Acknowledgements, biographies and contribution details are supplied in a separate author details file.","致谢、简介与作者贡献另交作者资料文件。","致謝、簡介與作者貢獻另交作者資料文件。")
      }
      section("Funding","funding")
      section("Conflict of interest","competing-interests")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("AI use declaration","ai-use")
    }else{
      section("Conflict of interest","anonymous-competing-interests")
      section("Ethics approval","anonymous-ethics")
      section("Consent to participate","anonymous-consent")
      section("AI use declaration","anonymous-ai-declaration")
    }
    let data=if named{s("data-availability")}else{s("anonymous-data-availability")}
    if has(data){heading(numbering:none)[Data availability];data}
    if named and present("cover-letter"){notice("The required cover letter is supplied separately.","投稿信另交。","投稿信另交。")}
    notes();section("Additional notes","notes")
    refs()
    if mode=="review-copy"{deferred(table,artwork:true);section("Supplementary material","supplementary")}
    else if present("supplementary"){notice("Supplementary material is supplied separately.","补充材料另交。","補充資料另交。")}
  }
}
