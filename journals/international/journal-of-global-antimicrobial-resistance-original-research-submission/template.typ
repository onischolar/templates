#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let mode=meta.at("document_mode",default:"submission")
  let named=not meta.is_blind and mode in ("submission","complete","cover")
  let authors=if named {meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:if mode in ("submission","complete"){3cm}else{1in},numbering:"1",number-align:top+right)
  set text(font:latin-serif,lang:"en",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par.line(numbering:if meta.at("line_numbers",default:true) and mode in ("submission","complete"){n=>text(size:8pt,str(n))}else{none},numbering-scope:"document")
  set par(justify:false,leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:22pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure:set block(above:8.7pt,below:8.7pt)
  show figure.caption:set align(left)
  show figure.caption:set block(width:100%)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:5pt,y:5pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  set footnote.entry(separator:none) if mode=="figures"
  show footnote.entry:set par(leading:15.6pt,first-line-indent:0pt)
  show footnote.entry:entry=>context {if mode not in ("figures","tables") or not query(<source-footnote>).any(m=>m.value==entry.note.location()) {entry}}
  let field(label,value,level:1)=if has(value) {
    heading(level:level,numbering:none,label)
    value
    parbreak()
  }
  let pair(label,value)=if has(value) {
    block(width:100%,[#strong[#label:] #value])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) {
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")) {render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:0pt)}
    else if has(s("bib_manual")){s("bib_manual")}
  }
  let declarations()={
    if ("ethics","funding","ai-disclosure","conflict-of-interest","genbank","author-approval","credit","author-contributions","consent","data-availability").any(k=>has(s(k))) or has(meta.at("genbank_accession",default:"")){heading(numbering:none)[Declarations]}
    field([Ethical approval],s("ethics"),level:2)
    field([Funding],s("funding"),level:2)
    field([Conflict of interest],s("conflict-of-interest"),level:2)
    if has(meta.at("genbank_accession",default:"")){pair([GenBank accession code],strong(underline(meta.genbank_accession)))}
    field([GenBank accession code],s("genbank"),level:2)
    field([Author approval],s("author-approval"),level:2)
    field([CRediT authorship contribution statement],s("credit"),level:2)
    field([Author contributions],s("author-contributions"))
    field([Informed consent],s("consent"))
    field([Data availability],s("data-availability"))
  }
  let titlepage()={
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    let affiliations=authors.map(units).flatten().dedup()
    for a in authors {
      a.name
      let keys=units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1))
      if keys.len()>0 {super(keys.join(","))}
      if a.at("corresponding",default:false) {super("*")}
      if has(a.at("email",default:"")){[ (#a.email)]}
      parbreak()
    }
    for (i,u) in affiliations.enumerate(){super(numbering("a",i+1));[ #u];parbreak()}
    for a in authors.filter(a=>a.at("corresponding",default:false)){
      pair([Corresponding author],a.name)
      pair([Email],a.at("email",default:""))
    }
    pair([Correspondence address],meta.at("correspondence_address",default:""))
    pair([Telephone],meta.at("correspondence_phone",default:""))
    pair([Fax],meta.at("correspondence_fax",default:""))
    pair([Present address],meta.at("present_address",default:""))
    pair([Group authorship],meta.at("group_authorship",default:""))
  }
  let abstract-part()={
    set par(first-line-indent:0pt)
    let groups=(([Objectives],("abstract-objective",)),([Methods],("abstract-methods",)),([Results],("abstract-results",)),([Conclusions],("abstract-conclusions",)))
    if has(s("abstract")) or groups.any(g=>g.at(1).any(k=>has(s(k)))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (label,ks) in groups{
        let vals=ks.filter(k=>has(s(k))).map(s)
        if vals.len()>0{pair(label,vals.join([ ]))}
      }
    }
    pair([Trial registration],meta.at("trial_registration",default:""))
    pair([Keywords],meta.keywords_list.join("; "))
  }
  let body-part()={
    counter(heading).update(0)
    set heading(numbering:"1.1")
    let body-field(label,value)=if has(value){heading(label);value;parbreak()}
    body-field([Introduction],s("introduction"))
    body-field([Materials and methods],s("methods"))
    s("body")
    parbreak()
    body-field([Results],s("results"))
    body-field([Discussion],s("discussion"))
    body-field([Conclusions],s("conclusions"))
  }
  let capture-art(body,only:false,notice:true)={
    show figure:f=>context {
      if f.kind not in (image,table) {if not only{f};return}
      let p=oni-parts(f)
      if p==none {if not only{f};return}
      let num=if f.numbering!=none{numbering(f.numbering,..f.counter.at(f.location()))}else{none}
      pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,translated:p.translated,note:p.note,num:num,supplement:f.supplement))<submission-art>])
      if not only and notice {[#f.supplement #if num!=none {num} #if f.kind==table or mode=="complete"{[appears after References.]}else{[is supplied separately. Select Export mode → Separate figures.]}]}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,body:t,title:none,translated:none,note:none,num:none,supplement:[Table]))<submission-art>#if not only and notice {[Unnumbered table appears after References.]}])
    if only {
      show selector(text).or(raw).or(quote):none
      show heading:none
      show ref:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-footnote>])}
      show list:none
      show enum:none
      show parbreak:none
      pdf.artifact(body)
    }else{body}
  }
  let replay(kind,legends:false)=context {
    for (i,item) in query(<submission-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
      if (kind==table and mode not in ("figures","tables") and not legends) or (not legends and i>0){pagebreak(weak:true)}
      let caption=if item.num!=none {block(width:100%,below:if legends {15.6pt}else{5pt},sticky:kind==table,[#strong[#item.supplement #item.num.] #if item.title!=none {item.title}])}
      if legends {caption}else if kind==table {caption;item.body}else{align(center,item.body);caption}
      if item.translated!=none{block(item.translated)}
      if item.note!=none{block(item.note)}
    }
  }
  let appendix()=if has(s("appendix")){
    let doc=s("appendix")
    let parts=if doc.func()==[].func(){doc.children}else{(doc,)}
    counter(heading).update(0)
    set heading(numbering:(..nums)=>{let n=nums.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}},supplement:[Appendix])
    let k=0
    let reset()={
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    reset()
    for part in parts{
      if part.func()==heading and part.depth==1{k+=1;reset();part}
      else{
        let i=calc.max(k,1)
        set figure(numbering:n=>numbering("A.1",i,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i,n))])
        part
      }
    }
    parbreak()
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Supplementary material],s("supplementary"))
    field([Supplementary references],s("supplementary-references"))
  }
  if mode=="highlights"{field([Highlights],s("highlights"))}
  else if mode=="graphical"{{show figure.where(kind:image):set figure(numbering:none);s("graphical-abstract")}}
  else if mode=="cover"{if has(meta.title){strong(meta.title)};field([Cover letter],s("cover-letter"))}
  else if mode=="supplement"{if has(meta.title){strong(meta.title)};supplement()}
  else if mode in ("figures","tables"){
    if has(meta.title){block(width:100%,strong(meta.title))}
    heading(numbering:none,if mode=="figures" {[Figures]}else{[Tables]})
    if mode=="tables"{replay(table)}
    capture-art(body-part(),only:true)
    capture-art(if mode=="figures"{s("figures")}else{s("tables")},notice:false)
    capture-art(appendix(),only:true)
    if mode=="figures"{replay(image)}
  }else{
    if named{titlepage()}else if has(meta.title){block(width:100%,strong(meta.title))}
    if has(s("abbreviations")){footnote(numbering:n=>[],[Abbreviations: #s("abbreviations")]);counter(footnote).update(0)}
    if has(s("abstract")) or ("abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
    abstract-part()
    if has(s("highlights")){if mode=="complete"{field([Highlights],s("highlights"))}else{[Highlights are submitted separately. Select Export mode → Separate highlights.]}}
    if ("introduction","methods","body","results","discussion","conclusions").any(k=>has(s(k))){pagebreak(weak:true);capture-art(body-part())}
    capture-art({s("figures");s("tables")})
    if has(s("appendix")){capture-art(appendix())}
    if named{declarations()}
    field([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],s("ai-disclosure"))
    if named{field([Acknowledgements],s("acknowledgements"))}
    refs()
    replay(table)
    context{if query(<submission-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none)[Figure legends]}}
    replay(image,legends:true)
    if has(s("figure-legends")){s("figure-legends");parbreak()}
    if mode=="complete"{replay(image)}
    if has(s("supplementary")) or has(s("supplementary-references")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{block(width:100%)[Supplementary material is submitted separately. Select Export mode → Separate supplement.]}
    }
    if has(s("graphical-abstract")){if mode=="complete"{{show figure.where(kind:image):set figure(numbering:none);field([Graphical abstract],s("graphical-abstract"))}}else{block(width:100%)[Graphical abstract is submitted separately. Select Export mode → Graphical abstract.]}}
    if mode=="complete" and named {field([Cover letter],s("cover-letter"))}
  }
}
