#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(if meta.is_blind and k in ("ethics","conflicts","data-availability","ai-disclosure"){k+"-blind"}else{k},default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(left:21.5mm,right:21.5mm,top:27.5mm,bottom:27.5mm),numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=if g("double_spacing",d:false){15.6pt}else{8.7pt}
  let paragraph-gap=if g("double_spacing",d:false){27.6pt}else{20.7pt}
  set par(first-line-indent:0pt,leading:lead,spacing:paragraph-gap,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if mode in ("manuscript","review-copy")
  show figure:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic",weight:"regular")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:5):set text(style:"italic",weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt,stroke:.5pt+black)
  show table:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set footnote.entry(separator:none)
  show footnote.entry:none
  show footnote:f=>[#h(.2em) (#f.body)]
  let table-body(body,after:none)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=("†","‡","§","|","¶","#").at(calc.rem(n - 1,6)) * (calc.floor((n - 1)/6) + 1)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    if after!=none{after}
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body,after:if p.above{none}else{[ #v(6pt,weak:true)#p.captions ]})
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:paragraph-gap,sticky:true,align(center,t))}
  let notice(body)=block(width:100%,above:6pt,below:6pt,body)
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:13.8pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(v=>v==u)+1)).join(",")
    if people.len()>0{block(width:100%,align(center,people.map(a=>[#strong(a.name)#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join([, ])))}
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #u])}
    for a in people{
      if has(a.at("address",default:"")) or has(a.at("email",default:"")) or has(a.at("orcid",default:"")) or a.at("corresponding",default:false){
        block(width:100%,[#a.name#if a.at("corresponding",default:false){[ (Corresponding author)]}#for v in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}])
      }
    }
    section("Contact details","contact-details")
    section("Present address","present-address")
  }
  let front()={
    title()
    if has(g("running_title")){block(width:100%,align(center,[(#g("running_title"))]))}
    if named{identity()}
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract")}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.sorted().join(", ")])}
  }
  let declarations()={
    if named{
      section("Acknowledgements","acknowledgements")
      section("Author contributions","author-contributions")
      section("Funding","funding")
    }else{
      section("Acknowledgements","acknowledgements-blind")
      section("Author contributions","author-contributions-blind")
      section("Funding","funding-blind")
    }
    section("Ethics statement","ethics")
    if present("conflicts") or (named and g("conflict_status")=="none"){
      heading(numbering:none)[Conflict of interest]
      if present("conflicts"){s("conflicts")}else{[The authors declare no conflict of interest.]}
    }
    section("Data resources","data-availability")
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      if mode!="supplement" or i>0{pagebreak(weak:true)}
      let letter=numbering("1",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("1.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("1.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:paragraph-gap,below:paragraph-gap,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body,source-only:false)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure:f=>context{
      if f.kind==image{
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((n:n,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{[]}else{p.footnotes}))<submission-art>])
        if not source-only{notice([Figure #n is submitted separately; its legend follows the references.])}
      }else if not source-only{f}
    }
    if source-only{
      show table:t=>pdf.artifact([])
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
  }
  let legends()=context{
    set par(leading:1.8pt,spacing:13.8pt)
    let rows=query(<submission-art>).map(m=>m.value)
    if rows.len()>0 or present("figure-legends"){
      if mode!="legends"{pagebreak(weak:true)}
      heading(numbering:none)[Figure legends]
      for r in rows{
        block(width:100%,above:6pt,below:5pt,[#strong[Figure #r.n.] #if r.title!=none{r.title}])
        if r.translated!=none{block(r.translated)}
        if r.note!=none{block(r.note)}
        if r.footnotes!=none{r.footnotes}
      }
      s("figure-legends")
    }
  }
  let main-text()={
    let body=s("body")
    let ai=s("ai-disclosure")
    if has(ai){
      let nodes=if has(body){body.at("children",default:(body,))}else{()}
      let i=nodes.position(n=>n.func()==heading and n.depth==1 and lower(number-text(n.body)) in ("methods","materials and methods","material and methods","methodology"))
      let stop=if i==none{nodes.len()}else{let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1);if n==none{nodes.len()}else{i+1+n}}
      let extra()={if i==none{heading[Methods]};heading(level:2)[AI disclosure];ai}
      for (j,n) in nodes.enumerate(){if j==stop{extra()};n}
      if stop==nodes.len(){extra()}
    }else{body}
    s("figures");s("tables")
  }
  let supplement()={
    title(t:[Supporting information])
    title()
    if named{identity()}
    section("Supplementary material legend","supplement-description")
    appendix()
    s("supplement")
  }
  if mode=="title-page"{front();return}
  if mode=="cover"{title(t:[Cover letter]);if named{front();s("cover-letter")};return}
  if mode=="legends"{capture({abstract();main-text()},source-only:true);legends();return}
  if mode=="supplement"{supplement();return}
  front()
  if mode=="manuscript"{capture({abstract();main-text()})}else{abstract();main-text()}
  declarations()
  refs()
  if mode=="manuscript"{legends()}else{section("Figure legends","figure-legends")}
  if present("appendix") or present("supplement") or present("supplement-description"){
    if mode=="review-copy"{pagebreak(weak:true);supplement()}
    else{notice([Appendices and supplementary material are supplied separately.])}
  }
  if named and present("cover-letter"){
    if mode=="review-copy"{pagebreak(weak:true);title(t:[Cover letter]);s("cover-letter")}
    else{notice([Cover letter is supplied separately.])}
  }
}
