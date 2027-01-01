#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let has(x)=x not in (none,[],[ ],"",())
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let mode=m("document_part",d:"main")
  let authors=if meta.is_blind{()}else{meta.authors}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let degrees=m("author_degrees").split(";")
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{
    let x=authors.find(a=>has(a.at("email",default:"")))
    if x!=none{corr=(x,)}
  }
  let unitindex(u)=str(units.position(x=>x==u)+1)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:1.8pt,spacing:13.8pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  let row(c,bold:false,size:12pt,space:4pt,sticky:false)=if has(c){
    block(width:100%,above:space,below:space,sticky:sticky,{
      set text(size:size,top-edge:1em,bottom-edge:0pt,weight:if bold{"bold"}else{"regular"})
      set par(first-line-indent:0pt,leading:calc.max(1.8pt,13.8pt - size),spacing:4pt)
      c
    })
  }
  let named(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let note(label,k)=if has(named(k)){row([#strong(label)#h(.5em)#named(k)])}
  let titlepage()={
    row(meta.title,bold:true,size:16pt,space:13.8pt,sticky:true)
    if authors.len()>0{
      row([#strong[Authors:]])
      row(authors.enumerate().map(((i,a))=>{
        let degree=degrees.at(i,default:"")
        let indexes=aff(a).map(unitindex)
        [#a.name#if has(degree){[, #degree]}#if indexes.len()>0{super(indexes.join(","))}]
      }).join(", "))
    }
    if units.len()>0{
      row([#strong[Author Institutions:]])
      for (i,u) in units.enumerate(){row([#super(str(i+1)) #u],space:1pt)}
    }
    for (label,key) in (([Abstract Word Count:],"abstract_word_count"),([Body Word Count:],"body_word_count"),([References:],"reference_count"),([Figures:],"figure_count"),([Tables:],"table_count")){
      if has(m(key)){row([#strong(label) #m(key)],space:1pt)}
    }
    if has(meta.title) or authors.len()>0{row([#strong[Article Type:] Original research],space:2pt)}
    if not meta.is_blind and (corr.len()>0 or has(s("correspondence")) or has(m("correspondence_address"))){
      row([#strong[Corresponding Author:]],sticky:true)
      for a in corr{
        row(a.name,space:1pt)
        for u in aff(a){row(u,space:1pt)}
        if has(a.at("email",default:"")){row([Email: #a.email],space:1pt)}
      }
      row(m("correspondence_address"),space:1pt)
      if has(s("correspondence")){s("correspondence")}
    }
  }
  let abs()={
    let labs=(("abstract-background","Background"),("abstract-methods","Methods"),("abstract-results","Results"),("abstract-conclusions","Conclusions"))
    if has(s("abstract")) or labs.any(x=>has(s(x.first()))) or has(m("trial_registration")){
      heading[Abstract]
      if has(s("abstract")){s("abstract")}
      for (k,l) in labs{if has(s(k)){row([#strong(l): #s(k)],space:13.8pt)}}
      if has(m("trial_registration")){row([#strong[Trial registration number:] #m("trial_registration")],space:13.8pt)}
    }
  }
  let part(k,title)=if has(s(k)){
    let doc=s(k)
    let items=doc.fields().at("children",default:(doc,))
    if not items.any(x=>x.func()==heading and x.fields().at("depth",default:1)==1){heading(title)}
    doc
  }
  show:oni-figures
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set align(left)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt)
  set table(align:left+horizon,inset:(x:4pt,y:4pt))
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3.8pt,spacing:4pt)
  set math.equation(numbering:"(1)")
  // The accepted manuscript places complete tables and figures after the main text.
  let collect-art(c)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context {
      let p=oni-parts(f)
      let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:data.body,title:data.title,note:data.note,translated:data.translated,footnotes:data.footnotes))<evidence-art>])
    }
    let visit(bit)={
      if bit==none{return}
      if bit.func()==table{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:bit,title:none,note:none,translated:none,footnotes:[]))<evidence-art>])}
      else if bit.func()==[].func() and bit.fields().at("children",default:()).len()>0{for child in bit.children{visit(child)}}
      else{bit}
    }
    visit(c)
  }
  let end-art()=context{
    let art=query(<evidence-art>).map(x=>x.value)
    for kind in (table,image){
      for a in art.filter(x=>x.kind==kind){
        pagebreak(weak:true)
        let caption={
          if has(a.title){row([#strong([#a.supplement#if a.n!=none{[ #a.n]}.]) #a.title],size:if kind==table{10pt}else{12pt},space:5pt)}
          if has(a.translated){row(a.translated,size:10pt)}
        }
        if kind==table{caption; a.body}else{align(center,a.body);caption}
        if has(a.note){row(a.note,size:10pt)}
        a.footnotes
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")) or slots.bib_entries.len()>0{
    heading[References]
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,hanging-indent:18pt)
  }
  let supplement()={
    row([Supplementary Appendix],bold:true,size:16pt,space:8pt,sticky:true)
    row(meta.title,bold:true,size:12pt,space:6pt)
    counter(heading).update(0)
    set heading(numbering:(..args)=>{let ns=args.pos(); if ns.len()==1{[Appendix #numbering("A",ns.first())]}else{numbering("A.1",..ns)}},supplement:[Appendix])
    for kind in (image,table){counter(figure.where(kind:kind)).update(0)}
    counter(math.equation).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    if has(s("representativeness")){row([Study population representativeness],bold:true,sticky:true);s("representativeness")}
    if has(s("appendix")){s("appendix")}
    if mode=="supplement" and not has(s("representativeness")) and not has(s("appendix")) and has(s("body")){s("body")}
  }
  if mode=="data-statement"{
    row([Data Sharing Statement],bold:true,size:16pt,space:8pt)
    row(meta.title,bold:true)
    if has(named("data-availability")){named("data-availability")}
  }else if mode=="supplement"{
    supplement()
    refs()
  }else{
    titlepage()
    if has(s("abstract")) or has(s("abstract-background")) or has(s("abstract-methods")) or has(s("abstract-results")) or has(s("abstract-conclusions")) or has(m("trial_registration")){
      pagebreak(weak:true)
      abs()
    }
    if has(s("body")) or ("introduction","methods","results","discussion","tables","figures","acknowledgements","funding","funding-blind","author-contributions","author-contributions-blind","ethics-statement","ethics-statement-blind","competing-interests","competing-interests-blind","data-availability","data-availability-blind","ai-disclosure","ai-disclosure-blind").any(k=>has(s(k))){
      pagebreak(weak:true)
      collect-art({
        part("introduction",[Introduction])
        part("methods",[Methods])
        part("results",[Results])
        if has(s("body")){s("body")}
        part("discussion",[Discussion])
        note([Ethics approval and informed consent:],"ethics-statement")
        note([Funding:],"funding")
        note([Author contributions:],"author-contributions")
        if not meta.is_blind and has(s("acknowledgements")){row([#strong[Acknowledgments:] #s("acknowledgements")])}
        note([Disclosures:],"competing-interests")
        note([Data sharing statement:],"data-availability")
        note([AI disclosure:],"ai-disclosure")
        if has(s("tables")){s("tables")}
        if has(s("figures")){s("figures")}
      })
    }
    end-art()
    if has(s("figure-legends")){part("figure-legends",[Figure Legends])}
    if has(s("appendix")) or has(s("representativeness")){
      if mode=="complete"{pagebreak(weak:true);supplement()}
      else{row([Supplementary appendix: export the Supplementary appendix file to include the supplementary content.],space:6pt)}
    }
    if has(s("bibliography")) or has(s("bib_manual")) or slots.bib_entries.len()>0{
      pagebreak(weak:true)
      refs()
    }
  }
}
