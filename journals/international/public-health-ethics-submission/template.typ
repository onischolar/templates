#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let main=mode in ("main","complete")
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:23.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let sec(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let paired(k,h)=if has(safe(k)){heading(numbering:none,outlined:false,h);safe(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let identity()=if named{
    for a in au{
      let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      block([#a.name#if units.len()>0{[: #units.join("; ")]}#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("phone",default:"")){[; Tel. #a.phone]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("orcid",default:"")){[; ORCID: #a.orcid]}#if has(a.at("present_address",default:"")){[; present address: #a.present_address]}#if a.at("corresponding",default:false){[ (Correspondence)]}])
    }
    if has(g("correspondence_address")){block([*Correspondence:* #g("correspondence_address")])}
  }
  let abstract()={sec("abstract",[Abstract]);if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.sorted(key:lower).join("; ")])}}
  let declarations()={sec("funding",[Funding],allow:named);sec("acknowledgements",[Acknowledgements],allow:named);paired("conflicts",[Conflict of Interests Declaration])}
  let title-page()={if has(g("article_type")){block([*Article type:* #g("article_type")])};title();if has(g("running_title")){block([*Running title:* #g("running_title")])};identity();abstract();declarations()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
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
      heading(numbering:none,outlined:false)[Notes]
      for r in rows{block(width:100%,[#metadata(none)#label("phe-note-"+str(r.n))#super(str(r.n)) #r.body])}
      s("notes")
    }
  }
  let graphic-alt(c, panel-caption:"")={
    if c==none{return ()}
    if c.func()==image{
      let value=c.at("alt",default:none)
      return (if value==panel-caption{none}else{value},)
    }
    let children=c.at("children",default:())
    if c.has("body"){children.push(c.body)}
    let local-caption=panel-caption
    if c.func()==align and c.has("body"){
      let values=c.body.at("children",default:())
      if values.any(v=>v.func()==image){
        let blocks=values.filter(v=>v.func()==block)
        if blocks.len()>0{local-caption=number-text(blocks.first().body).replace(regex("^\([a-z]\)\s*"),"")}
      }
    }
    children.map(x=>graphic-alt(x,panel-caption:local-caption)).flatten()
  }
  let alt-line(body,caption)={
    let values=graphic-alt(body)
    let cap=if caption==none{""}else{number-text(caption)}
    let missing(x)=x==none or x=="" or x==cap
    let supplied=values.filter(x=>not missing(x)).dedup()
    if supplied.len()>0{block([#strong[Alt text:] #supplied.join("; ")])}
    if values.len()==0 or values.any(missing){block([#strong[Alt text:] Add a description of this image for accessibility.])}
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
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,[#f.supplement #n appears at the end of the manuscript.])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<export-art>]);if not only{block([Table appears at the end of the manuscript.])}}
    if only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,legends:false,caption:true)=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
      if not legends and (i>0 or main){pagebreak(weak:true)}
      if kind==table{if cap!=none{block(width:100%,below:6pt,sticky:true,cap)};table-body(x.body)}
      else if not legends{align(center,x.body);if caption and cap!=none{block(width:100%,above:6pt,cap)}else if x.n!=none{block(width:100%,above:6pt,align(center,[#x.supplement #x.n]))}}
      else if cap!=none{block(width:100%,above:6pt,cap);alt-line(x.body,x.title)}
      if x.note!=none and (kind==table or legends or caption){x.note}
      if x.translated!=none and (kind==table or legends or caption){x.translated}
      if not legends{x.footnotes}
    }
  }

  let contents()={s("body");s("tables");s("figures");render-appendix()}
  let cover()={title();identity();sec("cover-letter",[Cover letter],allow:named);sec("biography",[Biographical statement],allow:named);sec("ai-disclosure",[AI tools],allow:named);sec("related-work",[Related published material],allow:named)}
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  if mode in ("figures","tables","legends"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    capture(contents(),only:true)
    if mode=="legends"{replay(image,legends:true);sec("figure-legends",[Additional figure legends])}else{replay(if mode=="tables"{table}else{image},caption:false)}
    return
  }
  title()
  identity()
  abstract()
  if named{declarations()}else{paired("conflicts",[Conflict of Interests Declaration])}
  body-notes(capture(contents()))
  notes()
  refs()
  replay(table)
  context{if query(<export-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true)}}
  replay(image,legends:true)
  sec("figure-legends",[Additional figure legends])
  replay(image,caption:false)
  if mode=="complete"{
    if has(s("supplement")){pagebreak(weak:true);sec("supplement",[Supplementary material])}
    if named and ("cover-letter","biography","ai-disclosure","related-work").any(k=>has(s(k))){pagebreak(weak:true);cover()}
  }else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
