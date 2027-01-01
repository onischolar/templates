#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:8pt,spacing:8pt,justify:false,first-line-indent:(amount:.25in,all:true))
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>emph([#h.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.45pt))
  show table.cell:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show table:set text(size:11pt)
  show footnote.entry:set par(leading:4pt,spacing:4pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:8pt,sticky:true,align(center,text(size:14pt,weight:"bold",meta.title)))}
  let author-info()=if named{
    for x in a{
      block(width:100%,strong(x.name))
      let aff=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(aff.join("; "))}
      for (lab,k) in (("Email","email"),("Address","address"),("ORCID","orcid")){
        if has(x.at(k,default:"")){block([#lab: #x.at(k)])}
      }
    }
    sec([Author note],"author-note")
  }
  let front()={
    title();author-info()
    sec([Abstract],"abstract")
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join("; ")])}
    for i in range(1,4){
      let cat=g("subject_"+str(i))
      let phrase=g("phrase_"+str(i))
      if has(cat) or has(phrase){block([Subject classification: #cat#if has(phrase){[ — #phrase]}])}
    }
    if has(g("area_review")){block([Area of review: #g("area_review")])}
  }
  let bib()=if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:11pt,leading:8pt,entry-spacing:8pt,hanging-indent:11pt)
  }
  let cover()={
    title()
    if named{
      author-info()
      let types=(regular:"Regular Manuscript",focused:"Focused Technical",lengthy:"Lengthy Manuscript")
      block([Manuscript type: #types.at(g("article_type",d:"regular"),default:"Regular Manuscript")])
      sec([Cover letter],"cover-letter")
      heading(numbering:none)[Financial conflicts of interest]
      s("conflicts")
      sec([Prior conference publication],"conference-prior-publication")
      sec([Code and data exception request],"exemption-request")
    }
  }
  let source-art(content,appendix:false) = {
    show figure.where(kind:image):none
    show figure.where(kind:table): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((appendix:appendix,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((appendix:appendix,kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<opre-note>).any(m=>m.value.origin==f.note.location()){f}}
  let table-body(body)=context {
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
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let art-dest(k,n)=label("opre-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if part in ("main","complete") and f!=none and f.func()==figure and query(<export-art>).any(m=>m.value.at("origin",default:none)==f.location()){
      let record=query(<export-art>).find(m=>m.value.at("origin",default:none)==f.location()).value
      if record.n!=none{
        let sup=if r.supplement==auto{f.supplement}else{r.supplement}
        link(art-dest(f.kind,record.n),[#if sup!=none{[#sup ]}#record.n])
      }else{r}
    }else{r}
  }
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{v(12pt,weak:true)}
      if not legends and part in ("main","complete") and x.n!=none{[#metadata(none)#art-dest(kind,x.n)]}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let pieces=ap.at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let a=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{a}else{a+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #a. #if h.body!=[Appendix]{h.body}]))
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let art-flow(b)={
    show figure.where(kind:table):set figure(alt:"See the table after references.")
    show figure.where(kind:table):capture
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    b
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<opre-note>).any(m=>m.value.origin==f.note.location()){f}}
  let nc=counter("opre-endnote")
  set footnote.entry(separator:none)
  let note-flow(b)={
    show footnote:f=>context{
      nc.step()
      context{
        let i=nc.get().first()
        [#metadata((index:i,body:f.body,origin:f.location()))<opre-note>#link(label("opre-note-"+str(i)),super(str(i)))]
      }
    }
    b
  }
  let endnotes()=context{
    let entries=query(<opre-note>).map(x=>x.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      for e in entries{block(width:100%,[#metadata(none)#label("opre-note-"+str(e.index))#super(str(e.index)) #e.body])}
      s("notes")
    }
  }
  if part=="title-page"{front();return}
  if part=="cover-letter"{cover();return}
  if part=="supplement"{
    title();author-info();heading(numbering:none)[Electronic Companion]
    if has(g("ec_note")){g("ec_note");parbreak()}
    note-flow(s("supplement"));endnotes();bib();return
  }
  if part=="tables"{all-art();separate-art(table);return}
  front()
  note-flow(art-flow({oni-run-in-headings(s("body"),levels:(4,5));s("tables");s("figures")}))
  if has(s(safe("code-data-statement"))) or (named and has(s("body"))){
    heading(numbering:none)[Data and Code Accessibility]
    s(safe("code-data-statement"))
  }
  sec([Data availability],safe("data-availability"))
  note-flow(art-flow(render-appendix()))
  if named{sec([Acknowledgments],"acknowledgements")}
  sec([Funding],safe("funding"))
  sec([Disclosures],safe("conflicts"))
  sec([Ethics approval],safe("ethics"))
  sec([AI disclosure],safe("ai-declaration"))
  endnotes()
  bib()
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  if part=="complete"{
    sec([Electronic Companion],"supplement")
    if named and (has(s("cover-letter")) or has(s("conference-prior-publication")) or has(s("exemption-request"))){pagebreak(weak:true);cover()}
  }
}
