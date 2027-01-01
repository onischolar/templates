#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let equal=authors.filter(a=>a.at("equal_contribution",default:false))
  let moved=authors.filter(a=>has(a.at("present_address",default:"")))
  let signs=("†","‡","§","‖","¶","#")
  let mark(a)={let i=moved.position(x=>x==a)+if equal.len()>0{1}else{0};signs.at(calc.rem(i,signs.len()))*calc.max(1,calc.floor(i/signs.len())+1)}
  let ai=s(if named{"ai-declaration"}else{"ai-declaration-blind"})
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let lead=if g("spacing",d:"proof")=="single"{2pt}else if g("spacing",d:"proof")=="one_and_half"{8pt}else{3.75pt}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1.25in,numbering:"1")
  set text(font:("New Computer Modern",)+latin-serif,size:10pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(leading:lead,spacing:4pt,first-line-indent:(amount:10pt,all:false),justify:true)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:8pt) if g("line_numbers",d:false) and mode in ("main","main-only","complete")
  set heading(numbering:"1.1")
  show heading:set text(size:14.35pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:2):set heading(numbering:none)
  show heading.where(level:3):set text(size:10pt,style:"italic")
  show heading.where(level:4):set text(size:10pt)
  show heading.where(level:5):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:5pt)
  show figure:set par.line(numbering:none)
  show figure:set block(above:8pt,below:8pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt)
  set table(inset:(x:4pt,y:3pt),align:left+top,stroke:(_,y)=>(top:if y==0{.5pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let table-body(body)=context{
    let start=here()
    counter("csbj-table-note").update(0)
    {
      show footnote:f=>{
        counter("csbj-table-note").step()
        context{
          let mark=numbering("a",counter("csbj-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<csbj-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<csbj-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      table-body(p.body)
      if not p.above{v(5pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let title()=if has(meta.title){
    block(width:100%,below:14pt,sticky:true,align(center,text(size:17pt,meta.title)))
  }
  let people()=if authors.len()>0{
    block(width:100%,below:6pt,align(center,text(size:12pt,authors.map(a=>[
      #a.name
      #let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1))
      #if ids.len()>0{super(ids.join(","))}
      #if a in contacts{super("*")}
      #if a in equal{super("†")}#if a in moved{super(mark(a))}
    ]).join(", ",last:", and "))))
    for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,align(center,[#super(str(i+1)) #u]))}
    for a in contacts{if has(a.at("email",default:"")){block(width:100%,below:3pt,align(center,[*Address correspondence to:* #link("mailto:"+a.email,a.email)]))}}
    if equal.len()>1{block(width:100%,below:4pt,align(center,[†These authors contributed equally to this work.]))}
    for a in moved{block(width:100%,below:4pt,align(center,[#super(mark(a)) Present address: #a.present_address]))}
    if has(s("author-note")){s("author-note")}
  }
  let field(k,label,numbered:false,allow:true)=if allow and has(s(k)){
    if numbered{heading(label)}else{heading(numbering:none,outlined:false,label)}
    s(k)
  }
  let abs()=if has(s("abstract")){
    pad(x:12pt,{
      set text(size:9pt)
      set par(leading:3.6pt,first-line-indent:0pt)
      if mode!="complete"{
        show figure:f=>[ (Figures and tables are not permitted in the abstract. See the complete proof.)]
        show table:t=>[ (Tables are not permitted in the abstract. See the complete proof.)]
        block(width:100%,align(center,strong([Abstract])))
        s("abstract")
      }else{block(width:100%,align(center,strong([Abstract])));s("abstract")}
    })
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:5pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let acknowledgements()={
    if (named and has(s("acknowledgements"))) or has(safe("funding")) or has(safe("author-contributions")) or has(ai){
      heading(numbering:none,outlined:false)[Acknowledgments]
      if named and has(s("acknowledgements")){s("acknowledgements");parbreak()}
      if has(ai){heading(level:2,numbering:none)[AI disclosure];ai;parbreak()}
      if has(safe("author-contributions")){heading(level:2,numbering:none)[Author Contributions];safe("author-contributions")}
      if has(safe("funding")){heading(level:2,numbering:none)[Funding];safe("funding")}
    }
    if has(safe("competing-interests")) or (named and has(s("body"))){heading(numbering:none)[Conflicts of Interest];safe("competing-interests")}
    if has(safe("data-availability")) or (named and has(s("body"))){heading(numbering:none)[Data Availability];safe("data-availability")}
  }
  let supplement()={
    heading(numbering:none,outlined:false)[Supplementary Materials]
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    if has(s("supplementary-note")){s("supplementary-note");parbreak()}
    if has(s("supplementary-information")){s("supplementary-information")}
    if has(s("supplementary-caption")){s("supplementary-caption")}
  }
  let cover()={
    heading(numbering:none,outlined:false)[Cover letter]
    title()
    if named{
      for a in authors{
        block(width:100%,below:4pt,[#a.name #if a in contacts{text("*")} #units(a).join("; ") #if has(a.at("email",default:"")){a.email} #if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}])
      }
    }
    field("cover-letter",[Summary and significance],allow:named)
    field("cover-confirmation",[Submission and authorship statement],allow:named)
    field("suggested-reviewers",[Suggested reviewers],allow:named)
    field("related-paper",[Related manuscripts],allow:named)
    if has(ai){heading(numbering:none,outlined:false)[AI disclosure];ai}
  }
  let appendix()={
  if has(s("appendix")){
    counter(heading).update(0)
    {
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>context{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body]))
      }
      let tag(n)=[#numbering("A",counter(heading).get().first())#n]
      set figure(numbering:tag)
      set math.equation(numbering:n=>[(#tag(n))])
      s("appendix")
    }
  }
  }
  let revised=g("submission_stage",d:"initial")=="revision"
  let collect-img(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let v=if p!=none{(title:p.title,body:p.body,note:p.note,footnotes:p.footnotes)}else{(title:if f.caption!=none{f.caption.body}else{none},body:f.body,note:none,footnotes:[])}
      pdf.artifact([#metadata((n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},..v))<csbj-art>])
    }
    show figure.where(kind:table):none
    show table:none
    show selector(text).or(heading,ref,math.equation,list,enum,parbreak,raw,quote,line,rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<csbj-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<csbj-hidden-note>).any(m=>m.value==f.note.location()) and not query(<csbj-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  if mode=="figures"{
    set page(numbering:none)
    for k in ("body","figures","tables"){if has(s(k)){collect-img(s(k))}}
    collect-img(appendix())
    context for (i,x) in query(<csbj-art>).map(it=>it.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,x.body)
      block(width:100%,[Figure #x.n: #if x.title!=none{x.title}])
      if x.note!=none{x.note}
      x.footnotes
    }
    return
  }
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{
    show link:it=>if repr(it.dest).starts-with("<oni-ref-"){it.body}else{it}
    title();people();supplement();return
  }
  title();people();abs()
  if meta.keywords_list.len()>0{block(width:100%,above:6pt,below:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  columns(2,gutter:24pt,{
  let submitted(content)={
  show figure.where(kind:image):f=>context {
    if revised and mode!="complete"{
      let p=oni-parts(f)
      if p!=none{block(width:100%,sticky:true,p.captions);if p.note!=none{p.note};p.footnotes}
      else if f.caption!=none{f.caption}
      [Figure supplied separately.]
    }else{f}
  }
  content
  }
  submitted({
  let doc=s("body")
  let ns=if has(doc){doc.at("children",default:(doc,))}else{()}
  let method=ns.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","material and methods","methodology"))
  let ethics()={
    if has(safe("ethics-approval")){heading(level:2,numbering:none)[Ethics approval];safe("ethics-approval")}
  }
  if method!=none{
    let next=ns.slice(method+1).position(e=>e.func()==heading and e.depth==1)
    let stop=if next==none{ns.len()}else{method+1+next}
    ns.slice(0,stop).join();ethics();ns.slice(stop).join()
  }else{
    ns.join()
    if has(safe("ethics-approval")){heading[Materials and Methods];ethics()}
  }
  })
  acknowledgements()
  submitted({
    if has(s("figures")){s("figures")}
    if has(s("tables")){s("tables")}
    field("figure-legends",[Figure legends])
    appendix()
  })
  if has(s("supplementary-information")) or has(s("supplementary-caption")) or has(s("supplementary-note")){
    if mode=="main-only"{
      heading(numbering:none)[Supplementary Materials]
      if has(s("supplementary-note")){s("supplementary-note");parbreak()}
      if has(s("supplementary-information")) or has(s("supplementary-caption")){[Supplementary Materials are supplied in a separate file; the references continue from this manuscript.]}
    }else{supplement()}
  }
  refs()
  })
  if mode=="complete" and named and ("cover-letter","cover-confirmation","suggested-reviewers","related-paper").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  if mode!="complete" and named and ("cover-letter","cover-confirmation","suggested-reviewers","related-paper").any(k=>has(s(k))){block(width:100%,above:5pt,[The cover letter is supplied separately.])}
}
