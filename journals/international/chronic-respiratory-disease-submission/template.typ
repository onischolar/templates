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
  let article=g("article_type",d:"research")
  let alt-abs=g("abstract_layout",d:"objectives")=="background"
  let lead=15.6pt
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1.25in,numbering:"1",number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure:set block(above:8pt,below:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:e=>context if not query(<crd-hidden-note>).any(m=>m.value==e.note.location()) and not query(<crd-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body)=context{
    let owner=here()
    let local=counter("crd-table-note")
    local.update(0)
    {
      show footnote:f=>{
        local.step()
        context{
          let mark=numbering("a",local.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<crd-table-note>]
        }
      }
      body
    }
    context for m in query(<crd-table-note>).map(r=>r.value).filter(r=>r.owner==owner){
      block(width:100%,above:3pt,[#super(m.mark) #m.body])
    }
  }
  let section(t,k)=if present(k){heading(t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let identities()=if named{
    let corr=people.position(a=>a.at("corresponding",default:false))
    if corr==none{corr=people.position(a=>has(a.at("email",default:"")))}
    for a in people{
      block(width:100%,strong(a.name))
      for v in a.affiliation_list.map(x=>x.at("name",default:"")).filter(has).dedup(){block(width:100%,v)}
      for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")).filter(has){block(width:100%,v)}
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
    }
    if corr!=none{
      let x=people.at(corr)
      let data=(x.name,x.at("address",default:""),x.at("phone",default:""),x.at("email",default:""),g("correspondence_fax")).filter(has)
      block([*Corresponding author:* #data.join("; ")])
    }
  }
  let declaration(t,k)={
    heading(level:2,t)
    if present(k){s(k)}else{[Not applicable]}
    parbreak()
  }
  let title-info()={
    title();identities()
    if named{
      section("Acknowledgements","acknowledgements")
      section("Author Contributions","author-contributions")
      if present("body") or mode=="title" or ("ethics","consent","consent-publication","conflict-of-interest","funding","data-availability").any(present){
        heading[Statements and Declarations]
        for (t,k) in (([Ethical considerations],"ethics"),([Consent to participate],"consent"),([Consent for publication],"consent-publication"),([Declaration of conflicting interest],"conflict-of-interest"),([Funding statement],"funding"),([Data availability],"data-availability")){
          declaration(t,k)
        }
      }
      section("Author note","author-note")
      section("AI declaration","ai-declaration")
    }
  }
  let abs()={
    let fields=(("abstract-objective",if alt-abs{[Background]}else{[Objectives]}),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",if alt-abs{[Conclusions]}else{[Discussion]}))
    if present("abstract") or fields.any(x=>present(x.first())){
      heading[Abstract]
      s("abstract")
      for (k,l) in fields{if present(k){if article in ("research","review","guideline-review"){block([#strong(l): #s(k)])}else{s(k);parbreak()}}}
    }
    if has(g("trial_registration")){block([*Trial registration:* #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body(grades:true)={
    show heading:h=>if grades and h.at("depth",default:1)<=3{
      let mark=("A","B","C").at(h.at("depth",default:1)-1,default:"C")
      block(width:100%,[#place(left+top,dx:-18pt,text(size:10pt,mark))#h])
    }else{h}
    let b=s("body")
    let pieces=if b==none{()}else{b.at("children",default:(b,))}
    let idx=pieces.position(x=>x.func()==heading and lower(number-text(x.body)) in ("methods","materials and methods","patients and methods"))
    let ethics=if present(safe("ethics")){block([*Ethical considerations:* #s(safe("ethics"))])}
    if idx!=none{pieces.slice(0,idx+1).join();ethics;pieces.slice(idx+1).join()}
    else{b;ethics}
    if present(safe("consent-publication")){block([*Consent for publication:* #s(safe("consent-publication"))])}
    s("figures");s("tables")
  }
  let marker(kind,n)=block(width:100%,above:3pt,below:3pt,[
    #place(right+top,dx:82pt,text(size:9pt,[Insert #if kind==table{[Table]}else{[Figure]} #n here]))
    #v(9pt)
  ])
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<crd-art>])
      if not only{marker(f.kind,n)}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none))<crd-art>#if not only{block([Table is placed at the end of the manuscript.])}])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,body:i,title:none,translated:none,note:none,footnotes:none))<crd-art>#if not only{block([Illustration is placed at the end of the manuscript.])}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<crd-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind)=context{
    let rows=query(<crd-art>).map(m=>m.value).filter(r=>r.kind==kind)
    for (i,r) in rows.enumerate(){
      if mode in ("main","complete") or i>0{pagebreak(weak:true)}
      let caption=if r.title!=none or r.n!=none{[#if kind==table{[Table]}else{[Figure]} #r.n. #r.title]}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if kind==table{table-body(r.body)}else{r.body}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let append()=if present("appendix"){{
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:"Appendix")
    show heading.where(level:1):h=>block(width:100%,[Appendix #counter(heading).display("A") #h.body])
    s("appendix")
  }}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0pt)}
    else{s("bib_manual")}
  }
  let supplements()={append();section("Supplementary material","supplement")}
  if mode=="cover"{title();identities();section("Cover letter",safe("cover-letter"))}
  else if mode=="title"{title-info()}
  else if mode=="supplement"{heading[Supplementary material];supplements();refs()}
  else if mode in ("figures","tables"){capture(body(grades:false),only:true);replay(if mode=="figures"{image}else{table})}
  else{
    title-info()
    if people.len()>0 and (present("abstract") or present("body")){pagebreak(weak:true);title()}
    abs()
    capture(body())
    refs()
    replay(table)
    replay(image)
    section("Figure legends","figure-legends")
    if mode=="complete"{supplements();section("Cover letter",safe("cover-letter"))}
    else{
      if present("appendix") or present("supplement"){block([Supplementary material is supplied separately.])}
      if present(safe("cover-letter")){block([The cover letter is supplied separately.])}
    }
  }
}
