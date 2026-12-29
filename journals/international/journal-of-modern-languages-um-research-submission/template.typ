#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"main")
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let primary=if contacts.len()>0{contacts.first()}else if authors.len()>0{authors.first()}else{none}
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let fin(k)=if named{s(k)}else{s(k+"-blind")}
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let folio=context counter(page).display("1")
  let running=if has(g("running_authors")){g("running_authors")}else{authors.map(a=>a.name).join(", ")}
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set page(paper:"us-letter",margin:1in,footer:align(right,text(size:11pt,folio)),
    header:if named and authors.len()>0 and mode!="figures-file"{context align(right,text(size:11pt,style:"italic",if measure(text(size:11pt,running)).width < 468pt {running}else if authors.len()>0{authors.first().name+if authors.len()>1{" et al."}else{""}}else{""}))}else{none})
  set par(justify:true,first-line-indent:(amount:1cm,all:true),leading:8.7pt,spacing:8.7pt)
  set heading(numbering:(..nums)=>numbering(if nums.pos().len()==1{"1."}else{"1.1"},..nums.pos()),supplement:[Section])
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:20.7pt,below:12pt)
  show heading:set align(left)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(size:12pt,style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:.8in,right:.5in),above:20.7pt,below:20.7pt,{
    set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:true)
    q.body
    if q.attribution!=none{parbreak();align(right,[— #q.attribution])}
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:7.25pt,spacing:7.25pt,justify:true)
  show footnote.entry:f=>context{if not query(<jml-source-note>).any(m=>m.value==f.note.location()){f}}
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:7pt)
  set figure.caption(separator:[. ])
  set table(align:center,inset:4pt)
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:11pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  show figure.caption:set block(width:100%,sticky:true,below:6pt)
  show figure.caption:set align(center)
  let titlepart(details:true)={
    block(width:100%,sticky:true,below:18pt,{set par(first-line-indent:0pt,justify:false,leading:11.6pt,spacing:11.6pt);align(right,text(size:16pt,weight:"bold",meta.title))})
    if details and named{
      for a in authors{
        block(width:100%,below:12pt,{
          align(right,{
            set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
            strong(a.name)
            if a==primary{super[\*]}
            if has(a.at("email",default:"")){parbreak();link("mailto:"+a.email,a.email)}
            for u in aff(a){parbreak();u}
            if has(a.at("orcid",default:"")){parbreak();link(if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid},[ORCID: #a.orcid])}
          })
        })
      }
      if has(g("mailing_address")){block(width:100%,align(right,g("mailing_address")))}
      if has(s("correspondence")){block(width:100%,align(right,s("correspondence")))}
      if has(s("author-note")){block(width:100%,align(right,s("author-note")))}
    }
    if has(s("abstract")){
      block(width:100%,above:14pt,sticky:true,emph(strong[Abstract]))
      block(width:100%,{
        set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:12pt,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
    if details and named and has(s("biodata")){section([Author(s) Biodata],s("biodata"))}
  }
  let app=heading.where(level:1,supplement:[Appendix])
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      if mode!="figures-file"{
        block(width:100%,sticky:true,above:20.7pt,below:12pt,context align(center,strong([Appendix #if query(app).len()>1{counter(heading).display("A")} #h.body])))
      }
    }
    s("appendix")
  }
  show ref:r=>context{
    let x=r.element
    if x!=none and x.func()==heading and x.level==1 and x.supplement==[Appendix] and query(app).len()==1{link(r.target,[Appendix])}
    else{r}
  }
  let record(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())
    pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<jml-art>])
  }
  if mode=="title-page"{titlepart()}
  else if mode=="figures-file"{
    {
      set footnote.entry(separator:none)
      set figure(alt:"Figure supplied separately.")
      show figure:f=>if f.kind==image{record(f)}else{pdf.artifact([])}
      show table:t=>pdf.artifact([])
      show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
      show selector(list).or(enum).or(parbreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jml-source-note>])}
      pdf.artifact({s("body");s("tables");s("figures");appendices()})
    }
    if has(s("figures")){
      show figure:f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      s("figures")
    }
    context{
      for (i,x) in query(<jml-art>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        align(center,x.body)
        block(width:100%,above:6pt,align(center,text(size:11pt,weight:"bold",[#x.supplement #x.n. #x.title])))
        if x.translated!=none{x.translated;parbreak()}
        if x.note!=none{x.note;parbreak()}
        x.footnotes
      }
    }
    if has(s("figure-legends")){section([Figure legends],s("figure-legends"))}
  }else{
    titlepart(details:named)
    s("body")
    s("tables")
    s("figures")
    if has(s("figure-legends")){section([Figure legends],s("figure-legends"))}
    if named{section([Acknowledgments],s("acknowledgements"));section([Funding],s("funding"))}
    section([Conflict of Interest],fin("competing-interests"))
    section([Ethics Approval],fin("ethics-statement"))
    section([Data Availability],fin("data-availability"))
    section([Declaration of Generative AI Use],fin("ai-disclosure"))
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}else{s("bib_manual")}
    }
    appendices()
  }
}
