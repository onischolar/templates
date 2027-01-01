#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,align(center,strong(h.body)))
  show heading.where(level:3):h=>strong([#h.body. ])
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong([#h.body. ])
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))}
  let author-info()=if named{
    for a in authors{
      block(width:100%,sticky:true,strong(a.name))
      let aff=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      if aff.len()>0{block(width:100%,aff.join("; "))}
      for (lab,k) in (("Email","email"),("Postal address","address"),("Phone","phone"),("Fax","fax"),("ORCID","orcid")){
        if has(a.at(k,default:"")){block([#lab: #a.at(k)])}
      }
    }
    if has(g("fax")){block([Correspondence fax: #g("fax")])}
  }
  let title-file()={
    title()
    author-info()
    if named and (has(s("author-biographies")) or has(s("acknowledgements")) or has(s("author-note"))){
      pagebreak(weak:true)
      sec([Author biographies],"author-biographies")
      sec([Acknowledgments],"acknowledgements")
      sec([Author note],"author-note")
    }
  }
  let bib()=if has(s("bibliography")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  let source-art(content,appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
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
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<jpssm-note>).any(m=>m.value.origin==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=str(counter("export-table-note").get().first())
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
  let art-dest(k,n)=label("jpssm-art-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  show ref:r=>context{
    let f=r.element
    if part in ("main","preview") and f!=none and f.func()==figure and query(<export-art>).any(m=>m.value.at("origin",default:none)==f.location()){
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
      if not legends and i>0{pagebreak(weak:true)}
      if not legends and part in ("main","preview") and x.n!=none{[#metadata(none)#art-dest(kind,x.n)]}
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
        let a=str(i+1)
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
    if n!=none{block(width:100%,align(center,[Place #f.supplement #n about here]))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let art-flow(b)={
    show figure.where(kind:image):set figure(alt:"See the figure after references.")
    show figure.where(kind:table):set figure(alt:"See the table after references.")
    show figure.where(kind:image):capture
    show figure.where(kind:table):capture
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    b
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()) and not query(<jpssm-note>).any(m=>m.value.origin==f.note.location()){f}}
  let nc=counter("jpssm-endnote")
  set footnote.entry(separator:none)
  let note-flow(b)={
    show footnote:f=>context{
      nc.step()
      context{
        let i=nc.get().first()
        [#metadata((index:i,body:f.body,origin:f.location()))<jpssm-note>#link(label("jpssm-note-"+str(i)),super(str(i)))]
      }
    }
    b
  }
  let endnotes()=context{
    let entries=query(<jpssm-note>).map(x=>x.value)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Notes]
      for e in entries{block(width:100%,[#metadata(none)#label("jpssm-note-"+str(e.index))#super(str(e.index)) #e.body])}
      s("notes")
    }
  }
  if part=="title-page"{set page(numbering:none);title-file();return}
  if part=="response"{title();sec([Revision notes],"response-to-reviewers");return}
  if part=="supplement"{title();heading(numbering:none)[Supplementary file for review];s("supplement");bib();return}
  if part in ("figures","tables"){set page(numbering:none);all-art();separate-art(if part=="tables"{table}else{image});return}
  if part=="preview"{title-file();pagebreak(weak:true)}
  title()
  if named and part=="main"{author-info()}
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if has(s("body")){pagebreak(weak:true)}
  let body-layout(b)={
    show heading.where(level:1):h=>if lower(number-text(h.body))!="introduction"{block(width:100%,above:12pt,below:6pt,sticky:true,align(center,strong(h.body)))}
    oni-run-in-headings(b,levels:(3,4,5))
  }
  note-flow(art-flow({body-layout(s("body"));s("tables");s("figures")}))
  for (k,t) in (("conflicts",[Disclosure statement]),("funding",[Funding]),("data-availability",[Data availability]),("ethics",[Ethics approval]),("ai-declaration",[AI disclosure])){
    sec(t,safe(k))
  }
  endnotes()
  bib()
  if has(s("appendix")){pagebreak(weak:true);note-flow(art-flow(render-appendix()))}
  context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}
  context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);separate-art(image)}
  if part=="preview"{sec([Supplementary file for review],"supplement");sec([Revision notes],"response-to-reviewers")}
}
