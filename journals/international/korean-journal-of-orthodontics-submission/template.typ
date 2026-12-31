#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let article=g("article_type",d:"original")
  let structured=article in ("original","systematic","review")
  let lead=8.7pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-sans,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:7pt,below:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:e=>context if not query(<kjo-hidden-note>).any(m=>m.value==e.note.location()) and not query(<kjo-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let local=counter("kjo-table-note")
    local.update(0)
    {
      show footnote:f=>{
        local.step()
        context{
          let mark=numbering("a",local.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<kjo-table-note>]
        }
      }
      body
    }
    context for m in query(<kjo-table-note>).map(r=>r.value).filter(r=>r.owner==owner){
      block(width:100%,above:3pt,[#super(m.mark) #m.body])
    }
  }
  show: oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(6pt,weak:true)}
    table-body(p.body)
    if not p.above{v(6pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,p.note)}
    if p.footnotes!=none{p.footnotes}
  }else{oni-figure-layout(p)})
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let identities()=if named{
    for a in people{
      block(width:100%,strong(a.name))
      for u in a.affiliation_list.map(x=>x.at("name",default:"")).filter(has).dedup(){block(width:100%,u)}
      let contact=(a.at("email",default:""),a.at("orcid",default:""),a.at("address",default:""),a.at("present_address",default:""),a.at("phone",default:"")).filter(has)
      if contact.len()>0{block(width:100%,contact.join("; "))}
    }
  }
  let title-info()={
    title();identities()
    if named{
      section("Author positions","author-positions")
      section("Author Contributions","author-contributions")
      section("Acknowledgements","acknowledgements")
      if present("funding"){section("Funding","funding")}
      else if g("no_funding",d:false){heading[Funding];[None to declare.]}
      section("Conflicts of Interest","conflicts")
      section("Author note","author-note")
    }
  }
  let abs()={
    let fields=(("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if present("abstract") or fields.any(x=>present(x.first())){
      heading[Abstract]
      s("abstract")
      for (k,l) in fields{if present(k){if structured{block(width:100%,[#strong(l): #s(k)])}else{s(k);parbreak()}}}
    }
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let ethics()=if present(safe("ethics")){block(width:100%,[*Ethics approval:* #s(safe("ethics"))])}
  let main-body()={
    let b=s("body")
    let pieces=if b==none{()}else{b.at("children",default:(b,))}
    let idx=pieces.position(h=>h.func()==heading and lower(number-text(h.body)) in ("materials and methods","methods","patients and methods"))
    if idx!=none{pieces.slice(0,idx+1).join();ethics();pieces.slice(idx+1).join()}
    else{b;if article!="case"{ethics()}else if present(safe("ethics")){if mode=="complete"{ethics()}else{block([Ethics approval is supplied with the cover letter.])}}}
    s("figures");s("tables")
  }
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<kjo-art>])
      if not only{if f.kind==table{block([Insert Table #n here])}else{block([Insert Figure #n here])}}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<kjo-art>#if not only{block([Table is provided after the references.])}])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none))<kjo-art>#if not only{block([Illustration is supplied separately.])}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<kjo-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,legends:false)=context{
    let rows=query(<kjo-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if r.title!=none or r.n!=none{
        block(width:100%,below:5pt,sticky:true,[#if kind==table{[Table]}else{[Figure]} #r.n. #r.title])
      }
      if not legends{if kind==table{table-body(r.body)}else{r.body}}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let append()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):it=>block(width:100%,[Appendix #counter(heading).display("A") #it.body])
    s("appendix")
  }}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let supplements()={append();section("Supplementary material","supplement");section("Supplementary video","supplementary-video")}
  if mode=="cover"{
    title();identities()
    if named{section("Cover letter","cover-letter")}
    if article=="case"{ethics()}
  }else if mode=="title"{title-info()}
  else if mode=="supplement"{heading[Supplementary material];supplements();refs()}
  else if mode in ("figures","tables"){
    capture(main-body(),only:true)
    replay(if mode=="tables"{table}else{image})
  }else{
    title-info()
    if people.len()>0 and (present("abstract") or present("body")){pagebreak(weak:true);title()}
    abs()
    if mode=="complete"{main-body()}
    else{capture(main-body())}
    section("Data Availability",safe("data-availability"))
    refs()
    context if query(<kjo-art>).any(m=>m.value.kind==image) or present("figure-legends"){
      pagebreak(weak:true)
      heading[Legends for Illustrations]
      s("figure-legends")
      if mode=="main"{replay(image,legends:true)}
    }
    context if mode=="main" and query(<kjo-art>).any(m=>m.value.kind==table){
      pagebreak(weak:true)
      replay(table)
    }
    if mode=="complete"{supplements();if named{section("Cover letter","cover-letter")}}
    else{
      if present("appendix") or present("supplement") or present("supplementary-video"){block([Supplementary material is supplied as a separate file.])}
      if named and present("cover-letter"){block([The cover letter is supplied separately.])}
    }
  }
}
