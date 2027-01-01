#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(x:1em))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:6pt,spacing:9pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:14pt,below:6pt,sticky:true)
  show heading.where(level:1):set text(size:14pt,weight:"bold")
  show heading.where(level:1): h=>if h.body==[Abstract]{h}else{upper(h)}
  show heading.where(level:2):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):h=>block(width:100%,above:8pt,below:5pt,emph(h.body))
  show heading.where(level:5):h=>block(width:100%,above:8pt,below:5pt,emph(h.body))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:image):set figure.caption(position:bottom,separator:[: ])
  show figure.where(kind:table):set figure.caption(position:top,separator:[: ])
  show figure.caption:set par(first-line-indent:0pt,leading:5pt,spacing:6pt)
  show figure.caption:set text(size:11pt)
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:5pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show raw.where(block:true):oni-raw-block
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let kids=c.at("children",default:())
    if c.has("body"){kids.push(c.body)}
    kids.map(graphic-alt).flatten()
  }
  let alt-values(body,title)=graphic-alt(body).filter(x=>has(x) and x!=number-text(title)).dedup()
  let alt-line(a)=block(width:100%,above:3pt,[*Alt text:* #if a.len()>0{a.join("; ")}else{[A distinct image description is required.]}])
  let figure-label(r)=if r.n!=none{block(width:100%,above:6pt,below:4pt,sticky:true,[*Figure #r.n:* #if has(r.title){r.title}])}
  let captured(body,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure file")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let words=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let img=if p==none{f.body}else{p.body}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
      let r=(n:n,title:words,body:img,alt:alt-values(img,words),note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes})
      pdf.artifact([#metadata(r)<ijc-figure>])
      if not only{
        figure-label(r)
        if has(r.translated){block(r.translated)}
        if has(r.note){block(r.note)}
        if has(r.footnotes){r.footnotes}
        alt-line(r.alt)
        block(width:100%,above:3pt,text(size:10pt,style:"italic",[Figure file supplied separately.]))
      }
    }
    if only{
      show figure.where(kind:table):none
      show table:none
      show text:none
      show heading:none
      show raw:none
      show ref:none
      show list:none
      show enum:none
      show quote:none
      show math.equation:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ijc-hidden-note>])}
      show parbreak:none
      show pagebreak:none
      pdf.artifact(body)
    }else{body}
  }
  let table-body(body)=context{
    let owner=here()
    let c=counter("ijc-table-note")
    c.update(0)
    {
      show footnote:f=>context{
        c.step()
        context{
          let mark=numbering("a",c.get().first())
          [#super(mark)#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ijc-table-note>]
        }
      }
      body
    }
    context{
      let notes=query(<ijc-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show footnote.entry:e=>context{if not query(<ijc-table-note>).any(m=>m.value.loc==e.note.location()) and not query(<ijc-hidden-note>).any(x=>x.value==e.note.location()){e}}
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    p.captions
    if p.note!=none{block(width:100%,above:4pt,below:5pt,p.note)}
    v(5pt,weak:true)
    table-body(p.body)
    p.footnotes
  }else{
    oni-figure-layout(p)
    if p.kind==image and mode in ("complete","supplement"){alt-line(alt-values(p.body,p.title))}
  })
  let images()=context{
    for (i,r) in query(<ijc-figure>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      figure(r.body,kind:image,numbering:none,alt:if r.alt.len()>0{r.alt.join("; ")}else{"Description not supplied."})
      figure-label(r)
      if has(r.translated){block(r.translated)}
      if has(r.note){block(r.note)}
      if has(r.footnotes){r.footnotes}
      alt-line(r.alt)
    }
  }
  let sect(t,k,required:false)=if required or present(k){heading(numbering:none,t);s(k);parbreak()}
  let title-block(t:title)=if has(t){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",t))}
  let identity()=if named{
    for a in authors{
      block(width:100%,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
      let detail=aff+("department","location","email","orcid","address").map(k=>a.at(k,default:"")).filter(has)
      if detail.len()>0{block(detail.join("; "))}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    sect("Author biography","biography")
    sect("Contact details","contact-details")
  }
  let abstract()={
    if present("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let body-with-ai()={
    let b=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Materials and Methods],[Materials and methods],[Methodology]))
    let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
    let ai()=if present(key){heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    for (i,x) in bits.enumerate(){if stop!=none and i==stop{ai()};x}
    if stop==none{ai()}
  }
  let appendix()=if present("appendix"){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:"A.1")
    show heading.where(level:1):h=>context block(width:100%,above:14pt,below:6pt,sticky:true,strong([APPENDIX #counter(heading).display("A"): #h.body]))
    s("appendix")
  }
  let main-content()={body-with-ai();s("tables");s("figures");appendix()}
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let data()={
    let key=if named{"data-availability"}else{"data-availability-blind"}
    if present(key) or present("supplementary-caption") or present("body"){
      heading(numbering:none)[Data Accessibility]
      s(key);parbreak()
      if present("supplementary-caption"){heading(level:2,numbering:none)[Supplementary files];s("supplementary-caption");parbreak()}
    }
  }
  let disclosures()={
    for (label,key) in (("Ethics and consent","ethics"),("Funding Information","funding"),("Authors’ contributions","author-contributions")){
      sect(label,if named{key}else{key+"-blind"})
    }
    if named{sect("Acknowledgements","acknowledgements")}
    sect("Competing interests",if named{"conflicts"}else{"conflicts-blind"},required:present("body"))
  }
  let cover()=if named{
    title-block(t:[Cover letter]);title-block();identity()
    sect("Cover letter","cover-letter")
    sect("Use of generative AI","ai-declaration")
  }
  let supplement()={
    title-block(t:[Supplementary material]);title-block()
    if named{identity()}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    if mode!="complete"{sect("Supplementary files","supplementary-caption");refs()}
  }
  if mode=="title"{title-block();identity();abstract()}
  else if mode=="cover"{cover()}
  else if mode=="figures"{
    title-block(t:[Figures])
    captured(main-content(),only:true)
    images()
    sect("Additional figure captions","figure-legends")
  }
  else if mode=="supplement"{supplement()}
  else{
    title-block()
    if named{identity()}
    abstract()
    if mode=="complete"{
      main-content()
    }else{captured(main-content())}
    data()
    disclosures()
    refs()
    sect("Additional figure captions","figure-legends")
    if mode=="complete"{
      if present("supplement"){pagebreak(weak:true);supplement()}
      if named and (present("cover-letter") or present("ai-declaration")){pagebreak(weak:true);cover()}
    }else{
      if present("supplement"){block([Supplementary material is supplied separately.])}
    }
  }
}
