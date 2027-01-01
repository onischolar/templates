#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults.with(table-align:left)
  let has(x)=x not in (none,"",[],[ ])
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let part=m("document_part",default:"main")
  let blind=meta.is_blind
  let authors=if blind{()}else{m("authors",default:())}
  let units=authors.map(a=>{
    let us=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
    if us.len()>0{us}else if has(a.at("affiliation",default:"")){(a.affiliation,)}else{()}
  })
  let orgs=units.flatten().dedup()
  let marked=authors.filter(a=>a.at("corresponding",default:false))
  let fallback=authors.find(a=>has(a.at("email",default:"")))
  let contacts=if marked.len()==0 and fallback!=none{(fallback,)}else{marked}
  let safe(k)=s(if blind{k+"-blind"}else{k})
  set document(title:m("title"),author:authors.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:center+bottom)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set align(left)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,align(center,underline(upper(h.body))))
  show heading.where(level:2):h=>context block(width:100%,above:16pt,below:15.6pt,sticky:true,underline([#if h.numbering!=none{[#numbering(h.numbering,..counter(heading).at(h.location())) ]}#h.body]))
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",size:11pt)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:15.6pt,first-line-indent:0pt)
  set table(stroke:(x:none,y:0.5pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:15.6pt)
  show footnote.entry:set par(leading:15.6pt)
  set math.equation(numbering:"(1)")
  let field(label,value)=if has(value){block(width:100%,[#strong(label) #value])}
  let section-title(label)=block(width:100%,sticky:true,align(center,underline(upper(label))))
  let section(k,label)=if has(s(k)){section-title(label);s(k)}
  let title-page()={
    if has(m("title")){block(width:100%,sticky:true,strong(m("title")))}
    if not blind{
      if authors.len()>0{
        block(width:100%,authors.enumerate().map(((i,a))=>{
          let marks=units.at(i).map(u=>numbering("a",orgs.position(x=>x==u)+1))
          [#a.at("name",default:"")#if marks.len()>0{super(marks.join(","))}#if a in contacts{super("*")}]
        }).join([, ]))
      }
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        let details=(a.at("address",default:""),if has(a.at("orcid",default:"")){[ORCID: #a.orcid]},if a not in contacts{a.at("email",default:"")}).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
      for a in contacts{
        let addr=m("correspondence_address")
        let bits=(a.name,if has(addr){addr}else{units.at(authors.position(x=>x==a)).join(", ")},a.at("email",default:"")).filter(has)
        field("Corresponding author:",bits.join([; ]))
      }
      if contacts.len()==0{field("Correspondence address:",m("correspondence_address"))}
      field("Telephone:",m("correspondence_phone"))
      field("Fax:",m("correspondence_fax"))
      field("Funding:",s("funding"))
      field("Declaration of competing interests:",s("conflict-of-interest"))
    }
  }
  let abstract-page()={
    if has(s("abstract")){section-title([Summary]);s("abstract")}
    if has(m("trial_registration")){field("Registration identifier:",m("trial_registration"))}
    let keys=m("keywords_list",default:())
    if keys.len()>0{field("Keywords:",keys.join("; "))}
  }
  let appendices(doc)=if has(doc){
    let pieces=doc.at("children",default:(doc,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
    for i in range(calc.max(1,starts.len())){
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,align(center,underline([APPENDIX #letter. #if h.body!=[Appendix]{h.body}])))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if starts.len()==0{heading(level:1,[Appendix])}
        pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
      }
    }
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<jcms-art>])
      if not only{block(width:100%,align(left,[#f.supplement #if n!=none{n} #if f.kind==table{[appears after References.]}else{[is supplied separately.]}]))}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<jcms-art> #if not only{[Table appears after References.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context {pdf.artifact([#metadata(f.location())<jcms-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  let mark(n)=numbering("a",n)
  let replay(kind,legends:false,art-only:false)=context for (i,p) in query(<jcms-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and not legends{pagebreak(weak:true)}
    let label=if p.n!=none{[#p.supplement #p.n. #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("jcms-note").update(0)
      {
        show footnote:f=>{counter("jcms-note").step();context [#super(mark(counter("jcms-note").get().first()))#metadata(f.location())<jcms-hidden-note>]}
        p.body
      }
      if p.note!=none{block(p.note)}
      for (j,n) in notes-of(p.body).enumerate(){block(width:100%,[#super(mark(j+1)) #n])}
    }else{
      if not legends{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[#p.supplement #p.n])}}else if label!=none{block(width:100%,label)}
    }
    if not art-only and p.translated!=none{block(p.translated)}
    if not art-only and kind!=table and p.note!=none{block(p.note)}
    if not art-only{p.footnotes}
  }
  show footnote.entry:e=>context if not query(<jcms-hidden-note>).any(m=>m.value==e.note.location()){e}
  let content()={
    s("body")
    s("tables")
    s("figures")
    if has(s("appendix")){appendices(s("appendix"))}
  }
  let refs-list()=if has(s("bibliography")) or has(s("bib_manual")){
    section-title([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  if part=="title-page"{title-page();return}
  if part=="cover-letter"{if not blind{title-page();section("cover-letter",[Cover letter])};return}
  if part=="supplement"{if has(m("title")){strong(m("title"))};section("supplementary",[Supplementary material]);return}
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(content(),only:true)
    if part=="tables"{section-title([Tables]);replay(table)}
    else if part=="captions"{section-title([Figure legends]);replay(image,legends:true);s("figure-legends")}
    else{section-title([Figures]);replay(image,art-only:true)}
    return
  }
  if has(m("title")) or (not blind and authors.len()>0){
    title-page()
    if has(s("abstract")) or has(s("body")) or m("keywords_list",default:()).len()>0{pagebreak(weak:true)}
  }
  let abstract-present=has(s("abstract")) or has(m("trial_registration")) or m("keywords_list",default:()).len()>0
  if abstract-present{abstract-page();if has(s("body")) or has(s("tables")) or has(s("figures")) or has(s("appendix")){pagebreak(weak:true)}}
  capture(content())
  let notes=(
    ("Author contributions",safe("author-contributions")),
    ("Ethical statement",safe("ethical-statement")),
    ("Data availability",safe("data-availability")),
    ("Declaration of AI use",safe("ai-disclosure")),
  ).filter(p=>has(p.last()))
  if (not blind and has(s("acknowledgements"))) or notes.len()>0{
    pagebreak(weak:true)
    if not blind{section("acknowledgements",[Acknowledgements])}
    for (label,v) in notes{section-title(label);v}
  }
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs-list()}
  context if query(<jcms-art>).any(x=>x.value.kind==table){pagebreak(weak:true);section-title([Tables]);replay(table)}
  context if query(<jcms-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);section-title([Figure legends]);replay(image,legends:true);s("figure-legends")}
  if part=="complete"{
    context if query(<jcms-art>).any(x=>x.value.kind==image){pagebreak(weak:true);section-title([Figures]);replay(image,art-only:true)}
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary material])}
    if not blind and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if not blind and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
