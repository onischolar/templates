#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let alt-required(values,title)={
    let cap=number-text(title)
    let missing(x)=x==none or x=="" or x==cap
    let a=values.filter(x=>not missing(x)).dedup()
    if a.len()>0{block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] #a.join("; ")])}
    if values.len()==0 or values.any(missing){block(width:100%,above:3pt,below:3pt,[#strong[Alt text:] Add a description of this image for accessibility.])}
  }
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let present(k)=has(s(k))
  let selected-file=g("document_part",d:"manuscript")
  let mode=if selected-file=="anonymous" {"manuscript"} else {selected-file}
  let named=not meta.is_blind and mode=="manuscript"
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt,weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let out=()
    for child in c.at("children",default:()){out+=graphic-alt(child)}
    if c.has("body"){out+=graphic-alt(c.body)}
    out
  }
  show:oni-figures.with(layout:p=>{
    let alt-line()=if p.kind==image{alt-required(graphic-alt(p.body),p.title)}
    if p.above{p.captions;alt-line();v(4pt);p.body}else{p.body;v(4pt);p.captions;alt-line()}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let section(k,t)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(left,strong(t)))}
  let note-content()={
    if present("acknowledgements"){s("acknowledgements")}
    if present("funding"){if present("acknowledgements"){parbreak()};s("funding")}
    if present("author-note"){if present("acknowledgements") or present("funding"){parbreak()};s("author-note")}
  }
  let first-page()={
    if has(meta.title){
      block(width:100%,below:15.6pt,sticky:true,align(left,[#strong(meta.title)#if named and ("acknowledgements","funding","author-note").any(present){footnote(note-content())}]))
    }
    if named{
      set par(first-line-indent:0pt)
      for a in people{
        block(width:100%,sticky:true,strong(a.name))
        for u in a.at("affiliation_list",default:()){let n=u.at("name_en",default:"");block(if has(n){n}else{u.at("name",default:"")})}
        if has(a.at("email",default:"")){block(a.email)}
      }
      if not has(meta.title) and ("acknowledgements","funding","author-note").any(present){footnote(note-content())}
      if present("contact-details"){block(s("contact-details"))}
    }
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    let mat=s("appendix")
    if not has(mat){return}
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:24pt,below:15.6pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let ethics()={
    let e=if named{s("ethics")}else{s("anonymous-ethics")}
    let c=if named{s("consent-participate")}else{s("anonymous-consent")}
    let pub=if named{s("consent-publication")}else{none}
    if has(e) or has(c) or has(pub){
      heading(numbering:none,level:2)[Research ethics]
      if has(e){e;parbreak()}
      if has(c){c;parbreak()}
      if has(pub){pub;parbreak()}
    }
  }
  let body()={
    let b=s("body")
    if not has(b){ethics();return}
    let seq=if b.has("children"){b.children}else{(b,)}
    let match=seq.position(h=>h.func()==heading and h.at("depth",default:1)==1 and lower(repr(h.body)).contains("method"))
    if match==none{b;ethics()}
    else{
      let next=range(match+1,seq.len()).find(i=>seq.at(i).func()==heading and seq.at(i).at("depth",default:1)==1)
      let end=if next==none{seq.len()}else{next}
      seq.slice(0,end).join()
      ethics()
      seq.slice(end).join()
    }
  }
  if mode=="supplement"{
    title(t:[Supplementary material])
    s("supplement")
    refs()
  }else{
    first-page()
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("jel_codes")){block([*JEL codes:* #g("jel_codes")])}
    body();s("tables");s("figures")
    if named{
      section("data-availability",[Data availability])
      section("conflicts",[Conflicts of interest])
      section("ai-declaration",[AI use declaration])
    }else{
      section("anonymous-data-availability",[Data availability])
      section("anonymous-conflicts",[Conflicts of interest])
      section("anonymous-ai-declaration",[AI use declaration])
    }
    refs();appendix()
    if present("supplement"){block(text(style:"italic",if meta.lang_code=="zh"{[請選擇獨立補充材料匯出補充資料。]}else{[Select Separate supplementary material to export the supporting file.]}))}
  }
}
