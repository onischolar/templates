#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(quote-inset:(x:1.25cm))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let main=mode in ("main","complete")
  
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:1.25cm,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set text(size:12pt,weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:c=>block(width:100%,sticky:true,{if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering) ])};c.body})
  show quote.where(block:true):set block(above:27.6pt,below:27.6pt)
  show figure.where(kind:image):set figure.caption(position:top)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){
    block(width:100%,below:6pt,sticky:true,{set par(first-line-indent:0pt,leading:2.4pt,justify:false);text(size:16pt,weight:"bold",meta.title)})
    if has(g("subtitle")){block(width:100%,below:6pt,sticky:true,{set par(first-line-indent:0pt,leading:2.4pt,justify:false);text(size:16pt,g("subtitle"))})}
  }
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a.at("corresponding",default:false){[ (Correspondence)]}])
    }
  }
  let abstract()={sec("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}}
  let declarations()={
    sec("funding",[Funding],allow:named)
    sec("acknowledgements",[Acknowledgements],allow:named)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt,hanging-indent:1.25cm)}else{s("bib_manual")}
  }
  let c=counter("phe-endnote")
  let body-notes(x)={
    show footnote:n=>context{
      c.step()
      context{
        let i=c.get().first()
        [#metadata((n:i,body:n.body,origin:n.location()))<phe-note>#link(label("phe-note-"+str(i)),super(str(i)))]
      }
    }
    x
  }
  let notes()=context{
    let rows=query(<phe-note>).map(x=>x.value)
    if rows.len()>0 or has(s("notes")){
      heading(numbering:none,outlined:false)[Endnotes]
      for r in rows{block(width:100%,[#metadata(none)#label("phe-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<phe-note>).any(m=>m.value.origin==f.note.location()){f}}
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions;v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:27.6pt,below:15.6pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately") if not only
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((n:n,body:body,title:caption,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{
        block(width:100%,sticky:true,[#strong[Figure #n] #caption])
        block(width:100%,[\[Figure #n here\]])
        if p!=none{p.note;p.translated;p.footnotes}
      }
    }
    if only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect).or(table).or(figure.where(kind:table)):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay()=context{
    let rows=query(<export-art>).map(m=>m.value)
    for (i,x) in rows.enumerate(){
      if i>0{pagebreak(weak:true)}
      block(width:100%,sticky:true,[#strong[Figure #x.n] #x.title])
      align(center,x.body)
      x.note;x.translated;x.footnotes
    }
  }
  let contents()={s("body");s("tables");s("figures")}
  let cover()=if named{
    set page(margin:(top:25mm,bottom:45mm,left:25mm,right:37.5mm))
    set par(first-line-indent:0pt,leading:1.8pt,spacing:6pt,justify:false)
    block(width:100%,sticky:true,text(font:("Arial Narrow",)+latin-sans,size:14pt,weight:"bold",[Nordicom Review manuscript cover letter]))
    title()
    block([*Word count:* #g("word_count")])
    heading(numbering:none)[Author details]
    identity();s("author-details")
    heading(numbering:none)[External funding & acknowledgements]
    s("funding");s("acknowledgements")
    heading(numbering:none)[Motivation]
    s("motivation")
    heading(numbering:none)[Disclosure of prior posting]
    s("prior-posting")
    if g("policy_confirmation",d:false){block([Editorial policies read and understood.])}
  }
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if mode=="figures"{capture({contents();render-appendix()},only:true);replay();return}
  title();identity();abstract()
  body-notes(if mode=="complete"{contents()}else{capture(contents())})
  if g("stage",d:"initial")=="accepted" or mode=="complete"{declarations()}
  else if named and (has(s("funding")) or has(s("acknowledgements"))){block([Funding and acknowledgements accompany the cover letter before peer review.])}
  refs();body-notes(if mode=="complete"{render-appendix()}else{capture(render-appendix())});notes()
  if mode=="complete"{
    if named{pagebreak(weak:true);cover()}
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
  }else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
