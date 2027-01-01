#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:29.4pt,first-line-indent:0pt,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:20.7pt,below:8.7pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<jcs-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jcs-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jcs-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<jcs-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in entries{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if entries.len()>0{counter(footnote).update(n=>n - entries.len())}
    }
  }

  let artwork(p)=if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let title-block()=if has(meta.title){block(width:100%,below:20.7pt,sticky:true,strong(meta.title))}
  let identity()=if named{
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,sticky:true,[#strong(a.name)#if a in selected or (selected.len()==0 and a==fallback){text("*")}])
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Address","address"),("Department","department"),("Location","location"),("E-mail","email"),("ORCID","orcid"),("Cell phone","phone"),("Present address","present_address")){
        let value=a.at(k,default:"");if has(value){block([#label: #value])}
      }
    }
    sect("Author note","author-note");sect("Contact details","contact-details")
    sect("Prospective reviewers","reviewer-suggestions")
    sect("Reviewers to exclude","reviewer-exclusions")
  }
  let title-page()={title-block();identity()}
  let abstract()={
    let fields=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if fields.any(available){heading(numbering:none)[Abstract];fields.filter(available).map(s).join([ ]);parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if named{sect("Acknowledgements","acknowledgements")}
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethical approval","ethics"),("Consent","consent"),("Data availability","data-availability"),("Authors’ contributions","author-contributions"),("AI use","ai-declaration")){sect(label,if named{k}else{k+"-blind"})}
    sect("Notes","notes")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:29.4pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","artwork"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jcs-art>])
        if mode=="main"{block(width:100%,above:8.7pt,below:8.7pt,align(center,strong[INSERT TABLE HERE]))}
      }else{x}
    }
  }
  let source()={
    oni-run-in-headings(bare-content(s("body")),levels:(4,5))
    bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{
      set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
      show heading.where(level:1):h=>block(width:100%,above:20.7pt,below:8.7pt,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
      bare-content(s("appendix"))
    }}
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<jcs-art>])
        if not source-only{block(width:100%,above:8.7pt,below:8.7pt,align(center,strong(upper([Insert #f.supplement #if n!=none{n} here]))))}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<jcs-art>]);if not source-only{pdf.artifact(block(width:100%,above:8.7pt,below:8.7pt,align(center,strong[INSERT TABLE HERE])))}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("jcs-independent-note").update(0)
    {
      show footnote:f=>{
        counter("jcs-independent-note").step()
        context{let mark=numbering("a",counter("jcs-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<jcs-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<jcs-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let separate-artwork()=context{
    for (i,r) in query(<jcs-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      let cap=if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}else if r.title!=none{block(r.title)}
      if r.kind==table{cap;v(5pt,weak:true);independent-table(r.body)}
      else{r.body;v(5pt,weak:true);cap}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    sect("Figure legends","figure-legends");sect("Table legends","table-legends")
  }
  let supplement()={
    title-block();heading(numbering:none)[Supplementary information]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title-page();if named{sect("Cover letter","cover-letter")};return}
  if mode=="supplement"{show:oni-figures.with(layout:artwork);supplement();refs();return}
  if mode=="artwork"{
    set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
    show footnote.entry:none
    capture(source(),source-only:true);separate-artwork();return
  }
  if named{title-page();if available("body") or available("abstract"){pagebreak(weak:true)}}
  else if mode=="complete"{title-block()}
  abstract()
  if mode=="complete"{{show:oni-figures.with(layout:artwork);source()}}else{capture(source())}
  declarations();refs()
  if mode=="complete"{
    sect("Figure legends","figure-legends");sect("Table legends","table-legends")
    if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);{show:oni-figures.with(layout:artwork);supplement()}}
    if named{sect("Cover letter","cover-letter")}
  }else{
    if available("figure-legends") or available("table-legends"){block([Figure and table legends accompany the separate artwork file.])}
    if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the submission separately.])}
    if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
  }
}
