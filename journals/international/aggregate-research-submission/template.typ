#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("output_part",d:"article")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=3pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:12pt,below:5pt,sticky:true)
  show heading.where(level:2):set text(size:11pt,style:"italic")
  show heading.where(level:3):set text(size:11pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:10pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure:set block(above:10pt,below:10pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let title(t:meta.title)=if has(t){block(width:100%,below:lead,sticky:true,text(size:16pt,weight:"bold",t))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let ident()=if named{
    set par(first-line-indent:0pt)
    let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    for (i,a) in authors.enumerate(){
      block([*#a.name*#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if i==0 and present("joint-authorship"){footnote(s("joint-authorship"))}])
      for v in (units(a).join("; "),a.at("address",default:""),a.at("email",default:""),a.at("orcid",default:"")){
        if has(v){block(v)}
      }
      if a.at("corresponding",default:false){block([Corresponding author])}
    }

  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead,hanging-indent:12pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let pieces=material.at("children",default:(material,))
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      counter(heading).update((i,0))
      {
        set figure(numbering:n=>letter+"."+str(n))
        set math.equation(numbering:n=>[(#(letter+"."+str(n)))])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:lead+8pt,below:lead,sticky:true,strong([Appendix #letter#if has(h.body) and h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=emph(numbering("a",counter("export-table-note").get().first()))
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let graphic-alt(c)={
    if c==none{return ()}
    if c.func()==image{return (c.at("alt",default:none),)}
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    children.map(graphic-alt).flatten()
  }
  let capture(body,source-only:false)={
    show figure:f=>context{
      if f.kind in (image,table){
        let p=oni-parts(f)
        let original=if p==none{f.body}else{p.body}
        let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        let descriptions=graphic-alt(original).filter(a=>has(a) and a!=number-text(title))
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:original,title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:if descriptions.len()>0{descriptions.join("; ")}else{f.at("alt",default:none)}))<submission-art>])
        if not source-only{
          block(width:100%,above:6pt,below:6pt,align(center,[Insert #f.supplement #n here]))
        }
      }else if not source-only{f}
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>
      #if not source-only{block(width:100%,above:6pt,below:6pt,align(center,[Insert table here]))}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect,pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<source-note>])}
      pdf.artifact(body)
    }else{body}
  }
  let deferred(kind)=context{
    for r in query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind){
      pagebreak(weak:true)
      if kind==table {
        if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:true,[#strong[#r.supplement #r.n.] #r.title])}
        table-body(r.body)
      }else{
        set figure(supplement:r.supplement,numbering:if r.n==none{none}else{_=>r.n},alt:if has(r.alt){r.alt}else{"Figure "+str(r.n)})
        oni-figure(r.body,kind:image,caption:r.title)
      }
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let declarations()={
    if named{
      section("author-contributions",[Author Contributions])
      if present("acknowledgements") or has(g("funding")){heading(numbering:none)[Acknowledgments];s("acknowledgements");if has(g("funding")){parbreak();g("funding")}}
      section("conflict-of-interest",[Disclosure])
      section("data-availability",[Data Availability])
      section("ethics-statement",[Ethics Statement])
    }else{
      section("conflict-of-interest-blind",[Disclosure])
      section("data-availability-blind",[Data Availability])
      section("ethics-statement-blind",[Ethics Statement])
    }
  }
  let manuscript()={s("body");s("figures");s("tables");appendix()}
  if mode=="toc-graphic"{
    show figure:f=>f.body
    if present("toc-graphic"){
      title(t:[For Table of Contents Only]);s("toc-graphic")
    }
  }else if mode=="cover"{title(t:[Cover letter]);title();ident();if named{s("cover-letter")}}
  else if mode=="supporting"{
    title(t:[Supporting information]);title();ident()
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    s("supporting-information");refs()
  }else{
    title();ident()
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
    capture(manuscript())
    declarations()
    refs()
    deferred(table)
    deferred(image)
    section("figure-legends",[Additional figure legends])
    if mode=="complete"{
      if present("toc-graphic"){pagebreak(weak:true);heading(numbering:none)[For Table of Contents Only];show figure:f=>f.body;s("toc-graphic")}
      section("supporting-information",[Supporting information])
      if named{section("cover-letter",[Cover letter])}
    }else{
      if present("toc-graphic"){block([The TOC graphic is supplied separately.])}
      if present("supporting-information"){block([Supporting information is supplied separately.])}
    }
  }
}
