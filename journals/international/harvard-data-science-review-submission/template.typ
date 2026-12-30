#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let math-style=g("format_profile",d:"text")=="mathematical"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let fs=if math-style{10pt}else{12pt}
  let lead=if math-style{3.1pt}else{15.6pt}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:if math-style{(x:91.8pt,top:91.8pt,bottom:.5in)}else{1in},numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:fs,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if math-style{12pt}else{.5in},all:true),leading:lead,spacing:if math-style{6pt}else{lead},justify:math-style)
  set heading(numbering:none)
  show heading:set text(size:fs,weight:"bold")
  show heading:set block(above:if math-style{12pt}else{24pt},below:if math-style{6pt}else{13.8pt},sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):h=>if math-style{context{
    let n=counter(heading).at(h.location())
    strong([#numbering("1.1.",..n) #h.body. ])
  }}else{h}
  show heading.where(level:3):set heading(numbering:none)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set heading(numbering:none)
  show heading.where(level:4):set text(size:fs - 1pt,weight:"bold")
  show heading.where(level:5):set heading(numbering:none)
  show heading.where(level:5):set text(size:fs - 1pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(center,text(size:if math-style{11pt}else{16pt},weight:"bold",meta.title)))}
  let section(k,t)=if has(s(k)){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(units).flatten().dedup()
  let ident()=if named{
    if authors.len()>0{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(aff.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in aff.enumerate(){align(center,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")){align(center,[#a.name: #link("mailto:"+a.email,a.email)])}
        if has(a.at("orcid",default:"")){align(center,[#a.name — ORCID: #a.orcid])}
        if has(a.at("present_address",default:"")){align(center,[Present address — #a.name: #a.present_address])}
      }
    }
    if has(g("academic_titles")){block([Author titles: #g("academic_titles")])}
    section("author-contributions",[Author contributions (CRediT)])
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let front()={
    title()
    ident()
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    section("media-summary",[Media Summary])
  }
  let table-body(body,note:none)=context{
    let tc=counter("hdsr-table-note")
    let start=here()
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{let mark=numbering("a",tc.get().first());[#super(mark)#metadata((mark:mark,body:f.body))<hdsr-tabnote>]}
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{for m in query(selector(<hdsr-tabnote>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    p.captions
    table-body(p.body,note:p.note)
    p.footnotes
  }else{oni-figure-layout(p)})
  set footnote.entry(separator:none)
  show footnote.entry:none
  let notes-in(content)={
    show footnote:f=>{
      counter("hdsr-endnote").step()
      context{let n=counter("hdsr-endnote").get().first();[#metadata((n:n,body:f.body))<hdsr-endnote>#super(str(n))]}
    }
    content
  }
  let notes()=context{
    let v=query(<hdsr-endnote>).map(m=>m.value)
    if v.len()>0{heading(numbering:none)[Endnotes];for x in v{block(width:100%,[#super(str(x.n)) #x.body])}}
  }
  let body()={
    counter(heading).update(0)
    set heading(numbering:"1.1.")
    let doc=s("body")
    let nd=if has(doc){doc.at("children",default:(doc,))}else{()}
    let groups=()
    let gr=(head:none,items:())
    for e in nd{
      if e.func()==heading and e.depth==1{
        if gr.head!=none or gr.items.len()>0{groups.push(gr)}
        gr=(head:e,items:())
      }else{gr.items.push(e)}
    }
    if gr.head!=none or gr.items.len()>0{groups.push(gr)}
    let ch=0
    for it in groups{
      if it.head!=none{ch+=1;it.head}
      if math-style{
        let n=calc.max(ch,1)
        counter(math.equation).update(0)
        set math.equation(numbering:m=>[(#numbering("1.1",n,m))],number-align:left)
        oni-run-in-headings(it.items.join(),levels:(2,))
      }else{it.items.join()}
      parbreak()
    }
    s("tables")
    s("figures")
    section("figure-legends",[Additional figure captions])
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1.",..ns.pos())})
    let nd=s("appendix").at("children",default:(s("appendix"),))
    let idx=0
    if not nd.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];idx=1;counter(heading).update(1)}
    for e in nd{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))],number-align:if math-style{left}else{right})
        e
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:fs,leading:lead,entry-spacing:if math-style{4pt}else{lead},hanging-indent:.5in)}else{s("bib_manual")}
  }
  let disclosure()={
    heading(numbering:none,outlined:false)[Disclosure Statement]
    if has(safe("disclosure")){safe("disclosure")}
    else if g("no_disclosures",d:false){
      if named and authors.len()>0{
        let names=if authors.len()==1{authors.first().name}else{authors.slice(0,authors.len() - 1).map(a=>a.name).join(", ")+" and "+authors.last().name}
        [#names #if authors.len()==1{[has]}else{[have]} no financial or non-financial disclosures to share for this article.]
      }
      else{[The authors have no financial or non-financial disclosures to share for this article.]}
    }
    if has(safe("funding")){parbreak();safe("funding")}
    if named{section("acknowledgements",[Acknowledgments])}
  }
  let repository()=if has(safe("data-repository")){
    heading(numbering:none,outlined:false)[Data Repository and Code]
    safe("data-repository")
  }
  let support()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary files])
  }
  if mode=="cover-letter"{title();if named{s("cover-letter")};return}
  if mode=="response"{title();if named{s("reviewer-response")};return}
  if mode=="supplement"{title();notes-in(support());notes();refs();return}
  front()
  notes-in({body();disclosure();appendix();repository()})
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if has-si and mode!="complete"{notice([Supplementary files are supplied separately.])}
  notes()
  refs()
  if mode=="complete"{
    if has-si{pagebreak(weak:true);notes-in(support())}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
    if named and has(s("reviewer-response")){pagebreak(weak:true);section("reviewer-response",[Response to reviewers])}
  }else{
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){notice([The response to reviewers is supplied separately.])}
  }
}
