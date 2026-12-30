#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13.8pt,below:13.8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"normal")
  show heading.where(level:5):set text(style:"italic")
  set table(stroke:none,inset:5pt,align:left+top)
  show table.cell:set par(first-line-indent:0pt)
  set figure(gap:6pt)
  let section(k,title)=if has(s(k)){heading(numbering:none,outlined:false,title);s(k)}
  let title()=if has(meta.title){align(center,text(weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(style:"italic",t))
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has)
  let author-info()={
    for a in authors{
      align(center,a.name)
      for u in units(a){align(center,u)}
      if has(a.at("email",default:"")){align(center,link("mailto:"+a.email,a.email))}
      if has(a.at("address",default:"")){align(center,a.address)}
      if has(a.at("present_address",default:"")){align(center,[Present address: #a.present_address])}
    }
  }
  let statements()={
    section("biography",[Author biographies])
    section("author-contributions",[Author contributions])
    section("acknowledgements",[Acknowledgments])
    heading(numbering:none,outlined:false)[Funding]
    if has(s("funding")){s("funding")}else if g("no_funding",d:false){[None declared.]}
    heading(numbering:none,outlined:false)[Conflicts of interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("no_conflicts",d:false){[None declared.]}
    section("data-availability",[Data availability])
    section("ethics",[Ethical approval])
    section("consent",[Consent])
    section("permission",[Permissions])
    section("ai-declaration",[AI declaration])
  }
  let title-page()={
    title()
    if named{author-info();if has(g("correspondence_address")){block([Corresponding author postal address: #g("correspondence_address")])};section("author-role",[Dual lead or senior authorship]);statements()}
  }
  let nodes(k)=if has(s(k)){s(k).at("children",default:(s(k),))}else{()}
  let contents-list()={
    heading(numbering:none,outlined:false)[Table of Contents]
    if has(s("abstract")){block[Abstract]}
    if has(s("abstract-translated")){block[Translated abstract]}
    if has(s("lay-summary")){block[Lay summary]}
    if has(s("teaser")){block[Teaser text]}
    let n=0
    for e in nodes("body"){
      if e.func()==heading{
        if e.depth==1{n+=1;block([#numbering("I.",n) #e.body])}
        else{block(inset:(left:(e.depth - 1)*.25in),e.body)}
      }
    }
    if has(s("bibliography")) or has(s("bib_manual")){block[References]}
    context{if query(<srcd-endnote>).len()>0{block[Endnotes]}}
    if has(s("appendix")){block[Appendices]}
    context{
      let art=query(<srcd-art>).map(m=>m.value)
      if art.any(x=>x.kind==table){block[Tables]}
      if art.any(x=>x.kind==image){block[Figures]}
    }
  }
  let front-section(k,title)=if has(s(k)){
    pagebreak(weak:true)
    section(k,title)
  }
  let front()={
    front-section("abstract",[Abstract])
    if has(g("clinical_registration")){block([Trial registration: #g("clinical_registration")])}
    front-section("abstract-translated",[Translated abstract])
    if meta.keywords_list.len()>0{block([_Keywords:_ #meta.keywords_list.join(", ")])}
    front-section("lay-summary",[Lay summary])
    front-section("teaser",[Teaser text])
  }
  let chapters()={
    counter(heading).update(0)
    show heading.where(level:1):set heading(numbering:"I.")
    let n=0
    for e in nodes("body"){
      if e.func()==heading and e.depth==1{
        n+=1
        pagebreak(weak:true)
      }
      e
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<srcd-art>])
      if not source-only{notice([Insert #f.supplement #n about here])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<srcd-art>]);if not source-only{notice([Insert table about here])}}
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<srcd-art>]);if not source-only{notice([Insert figure about here])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:none
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("srcd-table-note").update(0)
    {
      show footnote:f=>{
        counter("srcd-table-note").step()
        context{
          let mark=numbering("a",counter("srcd-table-note").get().first())
          [#super(mark)#metadata((mark:mark,body:f.body))<srcd-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{for m in query(selector(<srcd-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}}
  }
  let deferred(k)=context{
    let items=query(<srcd-art>).map(m=>m.value).filter(x=>x.kind==k)
    for (i,x) in items.enumerate(){
      if i>0 or mode not in ("figures","tables"){pagebreak(weak:true)}
      if x.title!=none{
        block(width:100%,sticky:true,{set par(first-line-indent:0pt);[*#x.supplement #x.n*]})
        block(width:100%,sticky:true,{set par(first-line-indent:0pt);emph(x.title)})
      }
      if k==table{table-body(x.body,note:x.note)}
      else{
        if x.n!=none and x.title!=none{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          figure(x.body,kind:image,caption:none)
        }else{align(center,x.body)}
        let vals=image-alt(x.body).filter(v=>v not in (none,"") and v!=alt-plain(x.title)).dedup()
        block(width:100%,[Alt text: #if vals.len()>0{vals.join("; ")}else{[Description to be supplied.]}])
        if x.note!=none{x.note}
      }
      if x.translated!=none{x.translated}
      if x.footnotes!=none{x.footnotes}
    }
  }
  let appendix()={
    if not has(s("appendix")){return}
    counter(heading).update(0)
    show heading.where(level:1):set heading(numbering:(..ns)=>[Appendix #numbering("A",ns.pos().first())])
    if not nodes("appendix").any(e=>e.func()==heading and e.depth==1){pagebreak(weak:true);heading(numbering:none)[Appendix A]}
    for e in nodes("appendix"){
      if e.func()==heading and e.depth==1{pagebreak(weak:true)}
      e
    }
  }
  let endnote-content(content)={
    show footnote:f=>{
      counter("srcd-endnotes").step()
      context{
        let n=counter("srcd-endnotes").get().first()
        [#metadata((n:n,body:f.body))<srcd-endnote>#super(str(n))]
      }
    }
    content
  }
  let endnotes()=context{
    let notes=query(<srcd-endnote>).map(m=>m.value)
    if notes.len()>0{
      pagebreak(weak:true)
      heading(numbering:none,outlined:false)[Endnotes]
      for x in notes{block(width:100%,[#super(str(x.n)) #x.body])}
    }
  }
  let source()={front();chapters();appendix();s("tables");s("figures")}
  show footnote.entry:none
  set footnote.entry(separator:none)
  if mode=="title-page"{title-page();return}
  if mode=="cover-letter"{title();if named{s("cover-letter")};return}
  if mode=="supplement"{title();section("supporting-information",[Supporting information]);section("supplementary",[Supplementary material]);return}
  if mode=="graphical-abstract"{title();section("graphical-abstract",[Graphical abstract]);return}
  if mode in ("figures","tables"){capture-art(source(),source-only:true);deferred(if mode=="figures"{image}else{table});return}
  set page(numbering:none)
  if mode=="complete"{title-page();pagebreak(weak:true)}else{title();if named{author-info();statements()}}
  contents-list()
  pagebreak(weak:true)
  set page(numbering:"1",number-align:top+right)
  counter(page).update(1)
  endnote-content(capture-art({front();chapters()}))
  refs()
  endnotes()
  endnote-content(capture-art({appendix();s("tables");s("figures")}))
  deferred(table)
  deferred(image)
  section("figure-legends",[Additional figure legends])
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if mode=="complete"{
    if has-si{pagebreak(weak:true);section("supporting-information",[Supporting information]);section("supplementary",[Supplementary material])}
    if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical abstract])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if has-si{notice([Supporting information is supplied separately.])}
    if has(s("graphical-abstract")){notice([The graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
}
