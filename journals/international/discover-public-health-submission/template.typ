#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let part=g("document_part",d:"main")
  let authors=if meta.is_blind{()}else{meta.authors}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:("Arial",)+latin-sans,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:5pt,spacing:6pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set heading(outlined:false,bookmarked:false)
  show heading.where(level:5):set heading(outlined:false,bookmarked:false)
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong([#h.body. ])
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:strong[Fig.],numbering:n=>strong(str(n)))
  show figure.where(kind:image):set figure.caption(separator:[ ])
  show figure.where(kind:table):set figure.caption(position:top)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:4pt,align:left+top)
  show table.cell:set par(leading:5pt,spacing:6pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote.entry:set text(size:12pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k)}
  let safe-sec(k,t)=if has(safe(k)){heading(numbering:none,level:2,t);safe(k)}
  let title-line()=block(width:100%,below:12pt,sticky:true,strong(meta.title))
  let front()={
    title-line()
    if not meta.is_blind{
      if authors.len()>0{
        for a in authors{
          block(a.name)
          for u in a.affiliation_list{block(u.name)}
          if has(a.at("orcid",default:"")){block(a.orcid)}
        }
      }
      if has(s("author-byline")){s("author-byline")}
      if has(g("author_byline")){block(g("author_byline"))}
      sec("author-details",[Author details])
      let corr=authors.find(a=>a.at("corresponding",default:false))
      if corr==none{corr=authors.find(a=>has(a.at("email",default:"")))}
      if corr!=none or has(g("correspondence_address")){
        heading(numbering:none)[Correspondence]
        if corr!=none{block(corr.name)}
        if has(g("correspondence_address")){block(g("correspondence_address"))}
        if corr!=none and has(corr.at("email",default:"")){block(corr.email)}
      }
    }
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract")}
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
  }
  let declarations()={
    if has(s("body")) or has(s("abstract")) or ("funding","data-availability","ethics-statement","author-contributions","competing-interests","consent","consent-publication","materials-availability","code-availability","ai-disclosure","human-animal-compliance").any(k=>has(safe(k))){
      heading(numbering:none)[Declarations]
      heading(numbering:none,level:2)[Funding]
      if has(safe("funding")){safe("funding")}
      else if g("funding_status")=="none"{[None declared.]}
      heading(numbering:none,level:2)[Data availability]
      safe("data-availability")
      safe-sec("author-contributions",[Author contributions])
      if has(safe("competing-interests")){safe-sec("competing-interests",[Competing interests])}
      else if g("conflict_status")=="none"{heading(numbering:none,level:2)[Competing interests];[None declared.]}
      safe-sec("ethics-statement",[Ethics approval])
      safe-sec("human-animal-compliance",[Research compliance])
      safe-sec("consent",[Consent to participate])
      safe-sec("consent-publication",[Consent for publication])
      safe-sec("materials-availability",[Materials availability])
      safe-sec("code-availability",[Code availability])
      safe-sec("ai-disclosure",[AI disclosure])
    }
  }
  show footnote.entry:f=>context{
    if not query(<discover-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let table-notes(c)=context{
    let start=here()
    counter("discover-table-note").update(0)
    {
      show footnote:f=>{
        counter("discover-table-note").step()
        context{
          let mark=numbering("a",counter("discover-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<discover-table-note>]
        }
      }
      c
    }
    context{
      let notes=query(selector(<discover-table-note>).after(start).before(here()))
      for m in notes{block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-notes(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:3pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let appendix()=if has(s("appendix")){
    let d=s("appendix")
    let ns=d.fields().at("children",default:(d,))
    let starts=range(ns.len()).filter(i=>ns.at(i).func()==heading and ns.at(i).fields().at("depth",default:1)==1)
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{[Appendix #numbering("A",n.pos().first())]}else{numbering("A.1",..n.pos())})
    if starts.len()==0{heading[Appendix];d}else{
      for (i,st) in starts.enumerate(){
        ns.at(st)
        let stop=starts.at(i+1,default:ns.len())
        ((if i==0{ns.slice(0,st)}else{()})+ns.slice(st+1,stop)).join()
      }
    }
  }
  let cover()=if not meta.is_blind{
    front()
    sec("cover-letter",[Cover letter])
    sec("reviewer-suggestions",[Suggested reviewers])
    sec("reviewer-exclusions",[Excluded reviewers])
    sec("reuse-material",[Reuse of material])
  }
  let supplement()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    sec("supplement",[Supplementary information])
  }
  if part=="cover-letter"{cover();return}
  if part=="title-page"{front();return}
  if part=="supplement"{supplement();sec("supplementary-caption",[Supplementary material captions]);return}
  front()
  abstract()
  s("body")
  s("figures")
  s("tables")
  appendix()
  if not meta.is_blind{sec("acknowledgements",[Acknowledgments])}
  declarations()
  if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:5pt,entry-spacing:5pt,hanging-indent:1.5em)}else{s("bib_manual")}
  }
  sec("figure-legends",[Figure legends])
  sec("table-legends",[Table legends])
  sec("supplementary-caption",[Supplementary material captions])
  if part=="complete"{
    supplement()
    if not meta.is_blind and ("cover-letter","reviewer-suggestions","reviewer-exclusions","reuse-material").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  }
}
