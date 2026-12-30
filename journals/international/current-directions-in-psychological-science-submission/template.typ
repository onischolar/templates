#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let pspi=g("journal_profile",d:"cdps")=="pspi"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:24pt,below:13.8pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure:set align(left)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt)
  show figure.caption:set align(left)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let section(k,t)=if has(s(k)){heading(numbering:none,outlined:false,t);s(k);parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let cover()={
    title()
    if has(g("word_count")){block([Word count: #g("word_count")])}
    if named{
      let a=authors.find(a=>a.at("corresponding",default:false))
      if a==none and authors.len()>0{a=authors.first()}
      if a!=none{
        block([Corresponding author: #a.name])
        for u in units(a){block(u)}
        if has(g("correspondence_address")){block(g("correspondence_address"))}
        else if has(a.at("address",default:"")){block(a.address)}
        if has(a.at("email",default:"")){block([Email: #link("mailto:"+a.email,a.email)])}
        if has(g("telephone")){block([Telephone: #g("telephone")])}else if has(a.at("phone",default:"")){block([Telephone: #a.phone])}
        if has(g("fax")){block([Fax: #g("fax")])}
      }
    }
  }
  let title-page()={
    title()
    if named{
      let corresponding=authors.find(a=>a.at("corresponding",default:false))
      if corresponding==none and authors.len()>0{corresponding=authors.first()}
      for a in authors{
        if pspi and a==corresponding{align(center,[#a.name#super("1")])}else{align(center,a.name)}
        for u in units(a){align(center,u)}
      }
      if pspi and corresponding!=none{
        let address=if has(g("correspondence_address")){g("correspondence_address")}else{corresponding.at("address",default:"")}
        let note=[Address correspondence to #corresponding.name#if has(address){[, #address]}#if has(corresponding.at("email",default:"")){[, #corresponding.email]}#if has(g("telephone")){[; telephone: #g("telephone")]}#if has(g("fax")){[; fax: #g("fax")]}.]
        if mode=="title-page"{block(above:18pt,[#super("1") #note])}
        else{counter("cdps-endnote").update(1);pdf.artifact([#metadata((n:1,body:note))<cdps-endnote>])}
      }
    }
    if pspi and has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let table-body(body,note:none)=context{
    let start=here()
    let tc=counter("cdps-table-note")
    tc.update(0)
    {
      show footnote:f=>{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#super(mark)#metadata((mark:mark,body:f.body))<cdps-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{for m in query(selector(<cdps-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  show:oni-figures.with(layout:p=>{
    if p.number!=none{block(width:100%,sticky:true,{set par(first-line-indent:0pt);strong(p.number)})}
    if p.title!=none{block(width:100%,sticky:true,{set par(first-line-indent:0pt);emph(p.title)})}
    p.words
    if p.kind==table{table-body(p.body,note:p.note)}
    else{p.body;if p.note!=none{block([#emph[Note.] #p.note])}}
    if p.translated!=none{p.translated}
    if p.footnotes!=none{p.footnotes}
  })
  show footnote.entry:none
  set footnote.entry(separator:none)
  let endnote-content(content)={
    show footnote:f=>{
      counter("cdps-endnote").step()
      context{
        let n=counter("cdps-endnote").get().first()
        [#metadata((n:n,body:f.body))<cdps-endnote>#super(str(n))]
      }
    }
    content
  }
  let endnotes()=context{
    let notes=query(<cdps-endnote>).map(m=>m.value)
    if notes.len()>0{
      heading(numbering:none,outlined:false)[Notes]
      for x in notes{block(width:100%,[#super(str(x.n)) #x.body])}
    }
  }
  let appendix()={
    if not has(s("appendix")){return}
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    let nodes=s("appendix").at("children",default:(s("appendix"),))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];idx=1;counter(heading).update(1)}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        e
      }
    }
  }
  let supp()={
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplemental material])
    appendix()
  }
  if mode=="cover-page"{cover();return}
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();endnote-content(supp());endnotes();refs();return}
  if not pspi{cover();pagebreak(weak:true)}
  title-page()
  pagebreak(weak:true)
  endnote-content({
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([_Keywords:_ #meta.keywords_list.join(", ")])}
    if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
    s("figures")
    s("tables")
    section("figure-legends",[Additional figure captions])
    section("recommended-reading",[Recommended Reading])
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements");parbreak();s("funding")
    }
    let coi=if named{s("conflict-of-interest")}else{s("conflict-of-interest-blind")}
    if has(coi) or (pspi and has(s("body"))) or g("no_conflict",d:false){
      heading(numbering:none)[Declaration of Conflicting Interests]
      if has(coi){coi}
      else if g("no_conflict",d:false){[The authors declare no conflicts of interest regarding the authorship or publication of this article.]}
    }
  })
  endnotes()
  refs()
  let has-si=has(s("supporting-information")) or has(s("supplementary")) or has(s("appendix"))
  if mode=="complete"{
    if has-si{pagebreak(weak:true);endnote-content(supp())}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if pspi and has(s("appendix")){pagebreak(weak:true);endnote-content(appendix())}
    if (pspi and (has(s("supporting-information")) or has(s("supplementary")))) or (not pspi and has-si){notice([Supplemental material is supplied separately for online publication.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
}
