#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in))
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"main")
  let kind=g("article_type",d:"research")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  let head=upper(if has(g("running_head")){g("running_head")}else{meta.title}).clusters()
  let short=head.slice(0,calc.min(50,head.len())).join("")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,header-ascent:.5in,header:context{
    set text(font:latin-serif,size:12pt)
    grid(columns:(1fr,auto),column-gutter:1em,short,counter(page).display())
  })
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:.5in,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show heading.where(level:1):set align(center)
  show heading.where(level:2).or(heading.where(level:3)):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):h=>[ #strong[#h.body.] ]
  show heading.where(level:5):h=>[ #strong[#emph[#h.body.]] ]
  show raw.where(block:true):oni-raw-block
  set math.equation(numbering:"(1)",supplement:[Equation],number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image).or(figure.where(kind:table)):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set table(inset:5pt,align:left+top,stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else{none})
  show table.cell:set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote(numbering:"1")
  show footnote.entry:e=>context{if not query(<jfc-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here();let c=counter("jfc-table-note");c.update(0)
    {
      show footnote:f=>context{c.step();context{let mark=numbering("a",c.get().first());[#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jfc-table-note>#super(mark)]}}
      body
    }
    context{
      let notes=query(<jfc-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>n - notes.len())}
    }
  }
  show:oni-figures.with(layout:p=>{
    let cap={p.words;if p.number!=none{block(width:100%,sticky:true,{set par(first-line-indent:0pt,leading:lead);[#strong(p.number)#linebreak()#emph(p.title)]});p.translated}else{p.captions}}
    if p.above{cap}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{cap}
    if has(p.note){block({set par(first-line-indent:0pt);p.note})};p.footnotes
  })
  let key(k)=if named{k}else{k+"-blind"}
  let section(label,k)=if present(k){heading(numbering:none,label);s(k);parbreak()}
  let body=s("body")
  let bodyparts=if has(body){body.at("children",default:(body,))}else{()}
  let includes(label)=bodyparts.any(x=>x.func()==heading and lower(number-text(x.body))==lower(label))
  let required(label,k,need:false)={if present(k){section(label,k)}else if need and not includes(label){heading(numbering:none,label)}}
  let title()=block(width:100%,sticky:true,align(center,strong(g("title"))))
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let identity()=if named{
    let all=authors.map(units).flatten().dedup()
    align(center,authors.map(a=>[#a.name#if units(a).len()>0 and all.len()>1{super(units(a).map(u=>str(all.position(x=>x==u)+1)).join(","))}]).join([, ]))
    for (i,u) in all.enumerate(){block(width:100%,align(center,[#if all.len()>1{super(str(i+1))}#u]))}
    let contact=authors.filter(a=>a.at("corresponding",default:false))
    if contact.len()==0{let a=authors.find(a=>has(a.at("email",default:"")));if a!=none{contact=(a,)}}
    if authors.len()>0 or present("author-note"){heading(numbering:none)[Author Note]}
    for a in authors{
      if has(a.at("orcid",default:"")){block([#a.name: ORCID #a.orcid])}
      if has(a.at("present_address",default:"")){block([#a.name: Present address #a.present_address])}
      if a in contact{block([Correspondence: #a.name#if has(a.at("email",default:"")){[; #a.email]}#if has(a.at("address",default:"")){[; #a.address]}#if has(a.at("phone",default:"")){[; #a.phone]}])}
      if has(a.at("note",default:"")){block(a.note)}
    }
    s("author-note");section("Acknowledgments","acknowledgements");section("Funding","funding");section("Contact details","contact-details")
  }
  let title-page()={v(42pt);title();v(lead);identity();if has(g("word_count")){block([Word count: #g("word_count")])}}
  let abstract()={
    heading(numbering:none)[Abstract]
    if present("abstract"){block({set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let declarations()={
    for (label,k) in (("Competing interests","conflicts"),("Data availability","data-availability"),("Ethics","ethics"),("Consent","consent"),("Author contributions","author-contributions")){section(label,key(k))}
    section("AI declaration",key("ai-declaration"))
  }
  let body-with-ai()={
    let k=key("ai-methods")
    if not present(k){oni-run-in-headings(body,levels:(4,5));return}
    let i=bodyparts.position(x=>x.func()==heading and x.at("depth",default:1)==1 and lower(number-text(x.body)) in ("method","methods","methodology"))
    let stop=if i==none{none}else{range(i+1,bodyparts.len()).find(j=>bodyparts.at(j).func()==heading and bodyparts.at(j).at("depth",default:1)==1)}
    if stop==none{oni-run-in-headings(body,levels:(4,5));section("Use of AI in methods",k)}else{oni-run-in-headings(bodyparts.slice(0,stop).join(),levels:(4,5));heading(level:2,numbering:none)[Use of AI in methods];s(k);parbreak();oni-run-in-headings(bodyparts.slice(stop).join(),levels:(4,5))}
  }
  let references()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true);heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let ap=s("appendix").at("children",default:(s("appendix"),))
    let cuts=range(ap.len()).filter(i=>ap.at(i).func()==heading and ap.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true);let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)};let stop=cuts.at(i+1,default:ap.len())
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set heading(numbering:none,supplement:[Appendix]);set figure(numbering:n=>letter+str(n));set math.equation(numbering:n=>"("+letter+str(n)+")")
        if cuts.len()==0{heading[Appendix #letter]}else{let h=ap.at(cuts.at(i));let l=h.at("label",default:none);let out=heading[Appendix #letter#linebreak()#h.body];if l!=none{[#out#l]}else{out}}
        oni-run-in-headings(range(start,stop).filter(j=>cuts.len()==0 or j!=cuts.at(i)).map(j=>ap.at(j)).join(),levels:(4,5))
      }
    }
  }
  let supplement()={title();heading(numbering:none)[Supplementary material];set figure(numbering:"S1");counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);s("supplement");section("Supplementary captions","supplementary-caption")}
  if mode=="title"{title-page();if named{declarations()};return}
  if mode=="supplement"{supplement();return}
  if named{title-page();pagebreak(weak:true)}
  if not named{title();if has(g("word_count")){block([Word count: #g("word_count")])}}
  abstract();pagebreak(weak:true);title();body-with-ai()
  required("Study materials",key("study-materials"),need:kind=="plan1")
  required("Research timeline",key("research-timeline"),need:kind=="plan1")
  required("Registration and analysis plan",key("registered-plan"),need:kind=="plan2")
  required("Post-Hoc Analyses","posthoc-analyses")
  required("Practical Implications","practical-implications",need:kind in ("research","plan2"))
  s("figures");s("tables");section("Additional notes","notes");declarations();references();appendix()
  section("Additional figure captions","figure-legends");section("Additional table notes","table-legends")
  if present("supplement") or present("supplementary-caption"){if mode=="complete"{pagebreak(weak:true);supplement()}else{section("Supplementary captions","supplementary-caption");block([Supplementary material is submitted separately.])}}
}
