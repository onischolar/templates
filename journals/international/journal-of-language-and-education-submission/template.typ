#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:), slots:(:))={
  show: oni-academic-defaults
  let part=meta.at("document_part",default:"main")
  let kind=meta.at("article_type",default:"original")
  let a=if meta.is_blind{()}else{meta.authors}
  let s(k)=slots.at(if meta.is_blind and k in ("ethics-statement","data-availability","competing-interests","funding","ai-disclosure","reviewer-response"){k+"-blind"}else{k},default:[])
  let g(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],(),[ ])
  let type-name=(original:"Original Research Article",systematic:"Systematic Review",scoping:"Scoping Review","meta-analysis":"Meta-Analysis","critical-review":"Critical Review",perspective:"Perspective Article",opinion:"Opinion Article").at(kind,default:"Original Research Article")
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,header:context {
    block(width:100%,text(size:12pt,align(left,{
      set par(leading:3.9pt,spacing:0pt,justify:false)
      counter(page).display("1")
      if has(g("short_title")){linebreak();if counter(page).get().first()==1{[Running head: #upper(g("short_title"))]}else{upper(g("short_title"))}}
    })))
  })
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(leading:3.9pt,spacing:6pt,justify:true,first-line-indent:0pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,above:10pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set align(left)
  show heading.where(level:4):set text(style:"italic")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:6):set heading(numbering:none)
  set figure(gap:5pt)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,above:4pt,below:4pt,align(left,{
    set par(first-line-indent:0pt,leading:3.9pt,spacing:6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:3.9pt,spacing:3pt,justify:false)
  show footnote.entry:f=>context {if not query(<jle-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,justify:false)
  let table-body(body)=context{
    let start=here()
    counter("jle-table-note").update(0)
    {
      show footnote:f=>{
        counter("jle-table-note").step()
        context{
          let mark=numbering("a",counter("jle-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jle-table-note>]
        }
      }
      body
    }
    context{
      for m in query(selector(<jle-table-note>).after(start).before(here())){
        block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      v(5pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
      p.footnotes
    }else{oni-figure-layout(p)}
  })
  let sec(k,label)=if has(s(k)){
    heading(numbering:none,outlined:false,label)
    s(k)
    parbreak()
  }
  let title()=if has(meta.title){block(width:100%,above:6pt,below:6pt,align(center,strong(meta.title)))}
  let authors()=if not meta.is_blind{
    let degrees=g("author_degrees").split(";")
    let positions=g("author_positions").split(";")
    for (i,x) in a.enumerate(){
      block(width:100%,align(center,[#x.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if has(positions.at(i,default:"")){[, #positions.at(i)]}]))
      for u in x.at("affiliation_list",default:()){if has(u.name){block(width:100%,align(center,u.name))}}
      if has(x.at("orcid",default:"")){block(width:100%,align(center,x.orcid))}
      if has(x.at("email",default:"")){block(width:100%,align(center,x.email))}
      if has(x.at("address",default:"")){block(width:100%,align(center,x.address))}
      if has(x.at("present_address",default:"")){block([#x.name — Present address: #x.present_address])}
      if has(x.at("note",default:"")){block([#x.name: #x.note])}
    }
    let contact=a.find(x=>x.at("corresponding",default:false))
    if contact==none{contact=a.find(x=>has(x.at("email",default:"")))}
    if contact!=none{block([Corresponding author: #contact.name#if has(contact.at("email",default:"")){[, #contact.email]}])}
    if has(g("correspondence")){g("correspondence");parbreak()}
    if has(s("contact-details")){s("contact-details");parbreak()}
  }
  let private-info()=if not meta.is_blind{
    sec("acknowledgements",[Acknowledgements])
    sec("funding",[Funding])
    sec("competing-interests",[Declaration of Competing Interests])
    sec("author-contributions",[Author Contributions])
  }
  let abs()={
    let fields=(("background",[Background]),("purpose",[Purpose]),("methods",[Method]),("results",[Results]),("conclusions",[Conclusion]))
    if has(s("abstract")) or fields.any(x=>has(s(x.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in fields{
        if has(s(k)){
          if kind in ("perspective","opinion"){s(k);parbreak()}else{block(width:100%,[#strong[#label.] #s(k)])}
        }
      }
    }
    if meta.keywords_list.len()>0{block([#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:3.9pt,entry-spacing:6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")){
    let content=s("appendix")
    let pieces=content.at("children",default:(content,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      pagebreak(weak:true)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,below:6pt,align(center,strong([APPENDIX #letter#linebreak()#if h.body!=[Appendix]{h.body}])))
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  if part=="title-page"{title();authors();private-info();return}
  if part=="cover"{
    if not meta.is_blind{
      heading(numbering:none)[Cover Letter]
      title()
      block([Article type: #type-name])
      authors()
      if has(g("word_count")){block([Word count: #g("word_count")])}
      if has(g("file_summary")){block([Files: #g("file_summary")])}
      sec("cover-letter",[Submission])
      sec("cover-novelty",[Novelty and relevance])
      sec("cover-disclaimer",[Disclaimer])
      sec("cover-prior-contact",[Prior contact])
      private-info()
      sec("suggested-reviewers",[Suggested reviewers])
      sec("cover-author-approval",[Author approval and signatures])
    }
    return
  }
  if part=="biography"{if not meta.is_blind{title();sec("author-biography",[Author biography])};return}
  if part=="contributions"{if not meta.is_blind{title();sec("author-contributions",[Author contribution statement])};return}
  if part=="response"{title();sec("reviewer-response",[Rebuttal letter]);return}
  if part=="supplement"{title();sec("supplementary",[Supporting material]);refs();return}
  if has(meta.title){block(width:100%,text(size:14pt,weight:"bold",[Article type: #type-name]))}
  title()
  if not meta.is_blind{authors()}
  abs()
  s("body")
  s("tables")
  s("figures")
  if not meta.is_blind{private-info()}else{sec("funding",[Funding]);sec("competing-interests",[Declaration of Competing Interests])}
  sec("ethics-statement",[Ethics Statement])
  sec("data-availability",[Data Availability Statement])
  sec("ai-disclosure",[AI disclosure])
  refs()
  appendices()
  if part=="preview"{
    sec("supplementary",[Supporting material])
    if not meta.is_blind{
      sec("author-biography",[Author biography])
      sec("cover-letter",[Cover Letter])
      sec("cover-novelty",[Novelty and relevance])
      sec("cover-disclaimer",[Disclaimer])
      sec("cover-prior-contact",[Prior contact])
      sec("suggested-reviewers",[Suggested reviewers])
      sec("cover-author-approval",[Author approval and signatures])
      sec("reviewer-response",[Rebuttal letter])
    }
  }else if has(s("supplementary")){block([Supporting material is supplied separately.])}
}
