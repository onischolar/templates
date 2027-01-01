#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:20pt,below:12pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    c.body
  }))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:4pt,spacing:7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:4pt,spacing:7pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<aej-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("aej-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<aej-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<aej-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:14pt,weight:"bold",t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details()={
    if authors.len()>0{
      let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let all=authors.map(affs).flatten().dedup()
      align(center,{
        let names=authors.map(a=>[#a.name#if all.len()>1 and affs(a).len()>0{super(affs(a).map(x=>str(all.position(v=>v==x)+1)).join(","))}])
        block(names.join([, ],last:if names.len()>2{[, and ]}else{[ and ]}))
        for (i,u) in all.enumerate(){block([#if all.len()>1{super(str(i+1))}#u])}
      })
      heading(numbering:none)[Author information]
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author: #a.name])}
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x){block([#lab: #x])}
        }
      }
    }
    sect("Author note","author-note")
    sect("Contact details","contact-details")
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      if available("trial-registration"){parbreak();[Trial registration: #s("trial-registration")]}
      parbreak()
    }
    if not available("abstract") and available("trial-registration"){sect("Trial registration","trial-registration")}
    if meta.keywords_list.len()>0{block(width:100%,above:7pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block(width:100%,above:7pt,[#emph[JEL classification:] #g("jel_codes")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
      set figure(numbering:n=>numbering("A.1",1,n))
      set math.equation(numbering:n=>[(A.#n)])
      heading(numbering:none)[Appendix A]
      content
    }
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
          set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:12pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    block([Journal of Economics and Business])
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
      for a in authors{block([#a.name#if units(a).len()>0{[; #units(a).join("; ")]}])}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{
        let email=a.at("email",default:"")
        if has(email){block([Corresponding author: #a.name; #email])}
      }
    }
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    let decl(t,k,required:false)=if required or available(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    decl("Funding","funding")
    heading(level:2,numbering:none)[Declaration of interest]
    if available("conflicts"){s("conflicts");parbreak()}
    else if g("conflict_status",d:"unspecified")=="none"{[Declarations of interest: none.];parbreak()}
    decl("Ethics approval","ethics")
    decl("Consent to participate","consent-participate")
    decl("Consent for publication","consent-publication")
    decl("CRediT author contributions","author-contributions")
    decl("Data availability","data-availability")
    decl("Use of generative AI","ai-declaration")
  }
  let blind-declarations()={
    sect("Funding","funding-blind")
    sect("Declaration of interest","conflicts-blind")
    sect("Ethics approval","ethics-blind")
    sect("Consent to participate","consent-participate-blind")
    sect("Consent for publication","consent-publication-blind")
    sect("Data availability","data-availability-blind")
    sect("Use of generative AI","ai-declaration-blind")
  }
  let disclosure()={
    title-block(t:[Declaration of interest details]);title-block()
    if named{
      if available("declaration-detail"){s("declaration-detail")}
      else if available("conflicts"){s("conflicts")}
      else if g("conflict_status",d:"unspecified")=="none"{[Declarations of interest: none.]}
    }
  }
  let highlights()={title-block(t:[Highlights]);s("highlights")}
  let section-graph()={pagebreak(weak:true);title-block(t:[Graphical abstract]);s("graphical-abstract")}
  let graph()={
    set page(width:13cm,height:5cm,margin:0pt,numbering:none)
    show image:set image(width:100%,height:100%,fit:"contain")
    show figure:f=>f.body
    s("graphical-abstract")
  }
  let has-private=authors.len()>0 or ("author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration").any(available)
  if mode=="title"{title-block();if named{author-details();sect("Acknowledgments","acknowledgements");declarations()}}
  else if mode=="statements"{title-block();if named{author-details();declarations()}else{blind-declarations()}}
  else if mode=="abstract"{title-block();abstract()}
  else if mode=="supplement"{supplement();refs()}
  else if mode=="highlights"{highlights()}
  else if mode=="graphical-abstract"{graph()}
  else if mode=="disclosure"{disclosure()}
  else{
    title-block(t:if available("abbreviations"){[#title#footnote(s("abbreviations"))]}else{title})
    if named and has-private{
      author-details()
      if available("body") or available("abstract"){pagebreak(weak:true)}
    }
    abstract()
    if available("abstract") and available("body"){pagebreak(weak:true);title-block()}
    {
      counter(heading).update(0)
      oni-run-in-headings(s("body"),levels:(4,5))
    }
    sect("Tables","tables")
    sect("Figures","figures")
    sect("Additional figure captions","figure-legends")
    if available("appendix"){pagebreak(weak:true);appendix()}
    if available("body") or available("bibliography") or available("bib_manual") or (named and has-private){if named{declarations()}else{blind-declarations()}}
    if named{sect("Acknowledgments","acknowledgements")}
    if available("bibliography") or available("bib_manual"){refs()}
    if mode=="complete"{
      if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}
      if available("highlights"){pagebreak(weak:true);highlights()}
      if available("graphical-abstract"){section-graph()}
      if named and available("declaration-detail"){pagebreak(weak:true);disclosure()}
    }
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if available("highlights"){block([Highlights are submitted separately.])}
      if available("graphical-abstract"){block([The graphical abstract is submitted separately.])}
      if named and available("declaration-detail"){block([The detailed declaration of interest accompanies submission separately.])}
    }
  }
}
