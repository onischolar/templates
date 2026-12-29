#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode = g("document_part",d:"manuscript")
  let named = not meta.is_blind and mode in ("title", "complete", "manuscript",)
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let short=g("short_title")
    if not has(short){
      short=""
      for w in meta.title.split(" "){
        if short!="" and (short+" "+w).len()>50{break}
        short=if short==""{w}else{short+" "+w}
      }
    }
    grid(columns:(1fr,auto),gutter:10pt,short,str(counter(page).get().first()))
  },footer:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:25.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)): set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:cap=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
    if cap.numbering!=none{strong([#cap.supplement #context cap.counter.display(cap.numbering)]);linebreak()}
    emph(cap.body)
  }))
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:4pt,align:left+top)
  show table:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let notice(body)=block(width:100%,above:8pt,below:8pt,text(size:10pt,style:"italic",body))
  let title()=if has(meta.title){block(width:100%,above:0pt,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let field(label,v)=if has(v){block([#label: #v])}
  let titlepage()={
    title()
    for a in authors{
      block(strong(a.name))
      let units=a.affiliation_list.map(u=>u.at("name",default:"")).filter(has)
      if units.len()>0{block(units.join("; "))}
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:""))){field(label,v)}
      for (label,v) in (("Position",a.at("position",default:"")),("Fax",a.at("fax",default:""))){field(label,v)}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author note","author-note")
    sect("Correspondence","contact-details")
    sect("Previous oral presentation","presentation-details")
    field("Submission date",g("submission_date"))
    sect("Acknowledgements","acknowledgements")
    sect("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")) {
      heading(level:2,numbering:none,label);if available(k){s(k)}else{[Not applicable]};parbreak()
    }
    sect("AI use disclosure","ai-declaration")
  }
  let abs()={
    if available("abstract"){heading(numbering:none)[Abstract];block(width:100%,s("abstract"));parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:12pt,below:12pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let note-anchor(n)=label("aeq-endnote-"+str(n))
  set footnote.entry(separator:none,clearance:0pt,gap:0pt)
  show footnote.entry:e=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    link(note-anchor(n),super(str(n)))
    pdf.artifact([#metadata((n:n,body:f.body))<aeq-endnote>])
  }
  let endnotes()=context{
    let notes=query(<aeq-endnote>).map(e=>e.value)
    if notes.len()>0{
      heading(numbering:none)[Notes]
      for e in notes{
        [#metadata(none)#note-anchor(e.n)#str(e.n). #e.body]
        parbreak()
      }
    }
  }
  let body-flow(x)=if has(x){oni-run-in-headings(x,levels:(4,5))}
  set footnote.entry(separator:none) if mode in ("figures","tables","figure-captions")
  show footnote.entry:e=>context if not query(<source-note>).any(m=>m.value==e.note.location()){e}
  let artwork(k,legends:false)={
    {
      show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
        let p=oni-parts(f)
        if p!=none and f.kind==k{
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          pdf.artifact([#metadata((raw:false,body:p.body,n:n,supplement:f.supplement,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes,alt:f.at("alt",default:none)))<export-art>])
        }
      }
      show table:t=>if k==table{context{pdf.artifact([#metadata((raw:true,body:t))<export-art>])}}
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact([#s("body") #s("tables") #s("figures")])
    }
    counter(footnote).update(0)
    context for (i,x) in query(<export-art>).map(m=>m.value).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if x.raw{x.body;continue}
      if legends{
        block(width:100%,above:8pt,[#if x.n!=none{strong([#x.supplement #x.n. ])}#x.title])
      }else{
        figure(x.body,kind:k,supplement:x.supplement,numbering:if x.n==none{none}else{n=>x.n},caption:x.title,alt:x.alt)
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  if mode=="title"{
    titlepage()
    endnotes()
    if not named {notice([Identifying details are omitted from this anonymous title page.])}
  }
  else if mode=="supplement"{
    title()
    if available("supplement"){heading(numbering:none)[Supplementary material];s("supplement")}
    if available("supplement"){endnotes();refs()}
  }
  else if mode=="figures"{
    title()
    artwork(image)
    endnotes()
  }
  else{
    if named and mode=="complete"{titlepage();pagebreak(weak:true)}
    if named and mode!="complete"{titlepage()}else{title()}
    abs()
    if available("abstract") and available("body"){pagebreak(weak:true)}
    body-flow(s("body"))
    if available("tables"){s("tables")}
    if available("figures"){s("figures")}
    endnotes()
    refs()
    if available("appendix"){
      pagebreak(weak:true)
      heading(numbering:none)[Appendix]
      body-flow(s("appendix"))
    }
    if mode!="complete" and available("supplement"){notice([Supplementary material is not included in this main manuscript.])}
    if mode=="complete" and available("supplement"){
      pagebreak(weak:true)
      heading(numbering:none)[Supplementary material]
      s("supplement")
    }
  }
}
