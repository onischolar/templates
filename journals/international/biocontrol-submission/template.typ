#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let typ=g("article_type",d:"original")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:if g("line_numbers",d:true) and mode in ("main","complete"){"1"}else{none},numbering-scope:"page")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<bioc-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("bioc-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<bioc-table-note>#super(mark)]
        }
      }
      body
    }
    context{
      let entries=query(<bioc-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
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
  let title-block()=if has(meta.title){block(width:100%,below:27.6pt,sticky:true,strong(meta.title))}
  let identity()=if named{
    let selected=authors.filter(a=>a.at("corresponding",default:false))
    let fallback=authors.find(a=>has(a.at("email",default:"")))
    for a in authors{
      block(width:100%,sticky:true,strong(a.name));if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author])}
      let units=a.at("affiliation_list",default:()).map(v=>if has(v.at("name_en",default:"")){v.name_en}else{v.at("name",default:"")}).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      for (label,k) in (("Address","address"),("Department","department"),("Location","location"),("E-mail","email"),("ORCID","orcid"),("Cell phone","phone"),("Present address","present_address")){
        let value=a.at(k,default:"");if has(value){block([#label: #value])}
      }
    }
    sect("Author note","author-note");sect("Contact details","contact-details")
    sect("Title note","source-note")
  }
  let title-page()={title-block();if named{let kinds=(original:"Original article",forum:"Forum paper",review:"Review",letter:"Letter to the Editor");block(kinds.at(typ,default:"Original article"));identity();sect("Acknowledgements","acknowledgements")}}
  let abstract()={
    let fields=("abstract","abstract-objective","abstract-methods","abstract-results","abstract-conclusions")
    if fields.any(available){heading(numbering:none)[Abstract];fields.filter(available).map(s).join([ ]);parbreak()}
    if available("trial-registration"){block([*Trial registration:* #s("trial-registration")])}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Data availability","data-availability"),("Authors’ contributions","author-contributions"),("Materials availability","materials-availability"),("Code availability","code-availability")){
      let field=if named{k}else{k+"-blind"}
      if k in ("funding","conflicts") and named{heading(numbering:none,label);s(field);parbreak()}else{sect(label,field)}
    }
    if not named{sect("Title note","source-note-blind")}
    sect("Notes","notes")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let bare-content(input)={
    if not has(input){return}
    if mode not in ("main","complete"){return input}
    let bits=input.at("children",default:(input,))
    for x in bits{
      if x.func()==table{
        pdf.artifact([#metadata((kind:table,n:none,body:x,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bioc-art>])
        if mode in ("main","complete"){block(width:100%,above:15.6pt,below:15.6pt,align(center,strong[Table follows the references.]))}
      }else{x}
    }
  }
  let source()={
    let b=bare-content(s("body"))
    let items=if has(b){b.at("children",default:(b,))}else{()}
    let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[METHODS]))
    let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).depth==1)}
    let ai()=sect("AI use declaration",if named{"ai-declaration"}else{"ai-declaration-blind"})
    oni-run-in-headings({for (i,x) in items.enumerate(){if stop!=none and i==stop{ai()};x};if stop==none{ai()}},levels:(4,5))
    bare-content(s("figures"));bare-content(s("tables"))
    if available("appendix"){{
      set heading(supplement:[Appendix],numbering:"A.1");counter(heading).update(0)
      show heading.where(level:1):h=>block(width:100%,above:27.6pt,below:15.6pt,sticky:true,strong([Appendix #counter(heading).display(h.numbering). #h.body]))
      bare-content(s("appendix"))
    }}
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind==image or f.kind==table{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:title,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes},supplement:f.supplement))<bioc-art>])
        if not source-only{block(width:100%,above:15.6pt,below:15.6pt,align(center,[#strong[#f.supplement #if n!=none{n}] follows the references.]))}
      }else if not source-only{f}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:[],supplement:[Table]))<bioc-art>]);if not source-only{pdf.artifact(block(width:100%,above:15.6pt,below:15.6pt,align(center,strong[Table follows the references.])))}}
    if source-only{
      set heading(outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:none;show footnote.entry:none
      pdf.artifact(body)
    }else{body}
  }
  let independent-table(body)=context{
    let start=here()
    counter("bioc-independent-note").update(0)
    {
      show footnote:f=>{
        counter("bioc-independent-note").step()
        context{let mark=numbering("a",counter("bioc-independent-note").get().first());[#super(mark)#metadata((mark:mark,body:f.body))<bioc-independent-note>]}
      }
      body
    }
    context{
      for m in query(selector(<bioc-independent-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
    }
  }
  let arranged-artwork()=context{
    show footnote.entry:none
    let entries=query(<bioc-art>).map(m=>m.value)
    let figures=entries.filter(r=>r.kind==image)
    let tables=entries.filter(r=>r.kind==table)
    if figures.len()>0 or available("figure-legends"){
      pagebreak(weak:true);heading(numbering:none)[Figure captions]
      for r in figures{
        if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}else if r.title!=none{block(r.title)}
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        {show footnote:f=>f.body;r.footnotes}
      }
      s("figure-legends")
    }
    for r in tables{
      pagebreak(weak:true)
      if r.n!=none{block(width:100%,sticky:true,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}else if r.title!=none{block(r.title)}
      if r.translated!=none{block(r.translated)}
      v(5pt,weak:true);independent-table(r.body)
      if r.note!=none{block(r.note)}
      {show footnote:f=>f.body;r.footnotes}
    }
    sect("Table legends","table-legends")
    for r in figures{
      pagebreak(weak:true)
      if r.n!=none{block(width:100%,sticky:true,strong([#r.supplement #r.n]))}
      r.body
    }
  }
  let supplement()={
    set par.line(numbering:none)
    title-block();block([BioControl]);if named{identity()}
    heading(numbering:none)[Supplementary information]
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement");sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-page();return}
  if mode=="cover"{title-page();if named{sect("Cover letter","cover-letter");sect("Suggested reviewers","reviewer-suggestions");sect("Excluded reviewers","reviewer-exclusions")};return}
  if mode=="supplement"{show:oni-figures.with(layout:artwork);supplement();refs();return}
  {set par.line(numbering:none);title-page()}
  if available("body") or available("abstract"){pagebreak(weak:true)}
  abstract();capture(source());declarations();refs()
  arranged-artwork()
  if mode=="complete"{
    if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);{show:oni-figures.with(layout:artwork);supplement()}}
    if named and available("cover-letter"){pagebreak(weak:true);{set par.line(numbering:none);sect("Cover letter","cover-letter")}}
  }else{
    if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the submission separately.])}
    if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
  }
}
