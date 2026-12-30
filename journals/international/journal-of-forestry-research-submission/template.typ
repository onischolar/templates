#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let correspondents=authors.filter(a=>a.at("corresponding",default:false))
  if correspondents.len()==0{let first=authors.find(a=>has(a.at("email",default:"")));if first!=none{correspondents=(first,)}}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode=="main"
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(top:.5pt,left:.5pt,right:.5pt),inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.where(kind:table):t=>context{
    let start=here()
    counter("jfr-table-note").update(0)
    {
      show footnote:f=>{
        counter("jfr-table-note").step()
        context{
          let m=numbering("a",counter("jfr-table-note").get().first())
          [#super(m)#metadata((mark:m,loc:f.location(),body:f.body))<jfr-table-note>]
        }
      }
      t
    }
    context for m in query(selector(<jfr-table-note>).after(start).before(here())){block(width:100%,above:3pt,[#super(m.value.mark) #m.value.body])}
  }
  show footnote.entry:f=>context if not query(<jfr-table-note>).any(m=>m.value.loc==f.note.location()){f}
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1)).join(","))}#if correspondents.any(x=>x.name==a.name){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if (("email","orcid","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")) and not correspondents.any(x=>x.name==a.name){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>[#x.name#if has(x.at("orcid",default:"")){[ (#x.orcid)]}]).join(", ")];parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let statements()={
    if named{section("acknowledgements",[Acknowledgements]);section("author-contributions",[Author contributions])}
    heading(numbering:none)[Funding]
    if has(safe("funding")){safe("funding");parbreak()}else if g("no_funding",d:false){[No specific funding.];parbreak()}
    heading(numbering:none)[Conflict of Interest]
    if has(safe("competing-interests")){safe("competing-interests");parbreak()}else if g("no_competing_interests",d:false){[The authors declare that they have no conflict of interest.];parbreak()}
    heading(numbering:none)[Data statement]
    if has(safe("data-availability")){safe("data-availability");parbreak()}
    statement("ai-declaration",[AI use disclosure])
  }
  let front()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let main-body()={
    let ordered=(("introduction",[Introduction]),("methods",[Materials and methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let ks=ordered.map(x=>x.first())
    let match-head(h)=if h==none{()}else{
      let v=lower(h.body.at("text",default:""))
      if v == "results and discussion"{("results","discussion")}
      else{
        let aliases=(introduction:"introduction",methods:"methods","materials and methods":"methods",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions")
        let k=aliases.at(v,default:v)
        if k in ks{(k,)}else{()}
      }
    }
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=()
    let group=(head:none,items:())
    for e in nodes{
      if e.func()==heading and e.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        group=(head:e,items:())
      }else{group.items.push(e)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let extra=has(safe("methods-ai")) or has(safe("ethics"))
    let ethical()={if has(safe("ethics")){heading(level:2,numbering:none)[Ethical considerations];safe("ethics");parbreak()};if has(safe("methods-ai")){heading(level:2,numbering:none)[AI use in methods];safe("methods-ai");parbreak()}}
    let available(k)=has(s(k)) or (k=="methods" and extra)
    let emit(k,label)={
      if k=="methods"{heading(numbering:none,label);ethical();if has(s(k)){s(k)}}
      else{section(k,label)}
    }
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for gr in groups{
      let matched=match-head(gr.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>ks.position(v=>v==k)))
        for (k,label) in ordered.slice(0,at){if k not in represented and k not in emitted and available(k){emit(k,label);emitted.push(k)}}
      }
      if gr.head!=none{gr.head}
      let meth="methods" in matched and "methods" not in emitted
      let ethics-head(e)=e.func()==heading and lower(e.body.at("text",default:""))=="ethical approval"
      if meth{ethical()}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      for e in gr.items{e}
      emitted+=matched
      parbreak()
    }
    for (k,label) in ordered{if k not in emitted and available(k){emit(k,label)}}
  }
  let contents()={
    main-body();s("tables");s("figures")
  }
  let appendices()=if has(s("appendix")){
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    counter(heading).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)",supplement:[Eq.])
    set heading(numbering:"A.1",supplement:[Appendix])
    section("appendix",[Appendix])
  }
  let supplement()={
    section("supporting-description",[Summary of supplementary material])
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary material])
  }
  let cover()=if named{
    section("cover-letter",[Cover letter])
    section("highlights",[Highlights])
    section("suggested-reviewers",[Suggested reviewers])
  }
  let graphical()=if has(s("graphical-abstract")) or has(s("graphical-abstract-text")){
    heading(numbering:none)[Graphical abstract]
    {set figure(numbering:none);s("graphical-abstract")}
    s("graphical-abstract-text")
  }
  if mode=="supplement"{title();supplement();return}
  if mode=="graphical-abstract"{graphical();return}
  if mode=="cover-letter"{if named{title();title-details();if has(g("telephone")){block([Telephone: #g("telephone")])};if has(g("fax")){block([Fax: #g("fax")])};cover()};return}
  title()
  if named{title-details();if has(g("telephone")){block([Telephone: #g("telephone")])};if has(g("fax")){block([Fax: #g("fax")])}}
  graphical()
  counter(figure.where(kind:image)).update(0)
  front();contents();appendices();statements();refs()
  supplement()
  if named and ("cover-letter","highlights","suggested-reviewers").any(k=>has(s(k))){pagebreak(weak:true);cover()}
}
