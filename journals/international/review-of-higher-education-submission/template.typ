#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(left:0.5in))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let available(k)=has(s(k))
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"manuscript")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let short=g("short_title")
    if not has(short){
      let a=""
      for w in str(meta.title).split(" "){
        let x=if a==""{w}else{a+" "+w}
        if x.len()>50{break}
        a=x
      }
      short=a
    }
    grid(columns:(1fr,auto),column-gutter:12pt,if has(short){upper(short)}else{[]},str(counter(page).get().first()))
  },footer:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:27.6pt,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,leading:lead,justify:false)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  let cap(n,t)=block(width:100%,sticky:true,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead)
    if has(n){strong(n);linebreak()}
    if has(t){emph(t)}
  })
  show figure.caption:c=>cap(if c.numbering==none{none}else{[#c.supplement #context c.counter.display(c.numbering)]},c.body)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set math.equation(numbering:"(1)",number-align:right)
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,strong(meta.title)))}
  let sec(label,k)=if available(k){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let keywords()=if meta.keywords_list.len()>0{block(width:100%,above:lead,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
  let authors-block()=if named{
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block(width:100%,above:lead,[#strong(a.name)#if units.len()>0{[: #units.join("; ")]}])
      for (label,v) in (("Address",a.at("address",default:"")),("Telephone",a.at("phone",default:"")),("Email",a.at("email",default:"")),("ORCID",a.at("orcid",default:"")),("Present address",a.at("present_address",default:""))){if has(v){block([#label: #v])}}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if ("author-note","acknowledgements","funding","conflicts").any(available){
      heading(numbering:none,outlined:false)[Author Note]
      s("author-note")
      for (label,k) in (("Acknowledgments","acknowledgements"),("Funding","funding"),("Disclosure","conflicts")){if available(k){parbreak();strong([#label:]);s(k)}}
    }
    sec("Author biographies","author-biography")
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none,outlined:false)[Abstract]
      {set par(first-line-indent:0pt);s("abstract")}
    }
    keywords()
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let ap=s("appendix")
  let ap-cuts=if has(ap){ap.at("children",default:(ap,)).filter(x=>x.func()==heading and x.at("depth",default:1)==1)}else{()}
  show ref.where(supplement:auto,form:"normal"): it=>context{
    let e=it.element
    if ap-cuts.len()<=1 and e!=none and e.func()==heading and e.level==1 and e.supplement==[Appendix]{link(it.target,[Appendix])}
    else{it}
  }
  let appendices()=if available("appendix"){
    let a=s("appendix")
    let xs=a.at("children",default:(a,))
    let cuts=range(xs.len()).filter(i=>xs.at(i).func()==heading and xs.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let multiple=cuts.len()>1
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:xs.len())
      pagebreak(weak:true)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{if multiple{letter}else{[]}}else{none})
        show heading.where(level:1):h=>block(width:100%,above:0pt,below:lead,sticky:true,align(center,strong([Appendix#if multiple{[ #letter]}#if h.body!=[Appendix]{linebreak();h.body}])))
        show figure.where(kind:table):set figure(numbering:n=>letter+str(n))
        show figure.where(kind:image):set figure(numbering:n=>letter+str(n))
        set math.equation(numbering:n=>[(#(letter+str(n)))])
        if cuts.len()==0{heading[Appendix]}
        oni-run-in-headings(xs.slice(start,stop).join(),levels:(4,5))
      }
    }
  }
  let contents()={
    oni-run-in-headings(s("body"),levels:(4,5));s("tables");s("figures")
  }
  let capture(content)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately")
    show figure.where(kind:table):set figure(alt:"Table supplied separately")
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<rhe-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<rhe-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rhe-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<rhe-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let replay()=context{
    for (i,x) in query(<rhe-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      if has(x.title){cap(if has(x.n){[#x.supplement #x.n]}else{none},x.title)}
      if x.kind==table{x.body}else{align(center,x.body)}
      x.note;x.translated;x.footnotes
    }
  }
  if mode=="title"{title();authors-block();return}
  if mode=="artwork"{set heading(bookmarked:false,outlined:false);set footnote.entry(separator:none);capture({contents();appendices()});replay();return}
  let response=if named{s("reviewer-response")}else{s("reviewer-response-blind")}
  if has(response){heading(numbering:none,outlined:false)[Response to reviewers and editor];response;pagebreak(weak:true)}
  title()
  abstract()
  if named{authors-block()}
  if (available("abstract") or meta.keywords_list.len()>0 or named and authors.len()>0) and (available("body") or available("tables") or available("figures")){pagebreak(weak:true);title()}
  contents()
  refs()
  appendices()
  if available("supplement"){pagebreak(weak:true);sec("Supplementary material","supplement")}
}
