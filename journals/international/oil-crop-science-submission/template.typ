#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let main=mode in ("main","revision","complete")
  let line-on=g("line_numbers",d:true) and main
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=au.map(units).flatten().dedup()
  let contacts=au.filter(a=>a.at("corresponding",default:false))
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center,header:if main and has(g("running_title")){align(right,text(size:10pt,g("running_title")))}else{none})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:29.4pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:10pt) if line-on
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:20.7pt,below:8.7pt,sticky:true)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:8.7pt,spacing:8.7pt,first-line-indent:0pt)
  set table(inset:4pt,align:left+top,stroke:(_,y)=>if y==0{(top:.7pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let paired(k,label)=if has(safe(k)){heading(numbering:none,outlined:false,label);safe(k);parbreak()}
  let title()={
    if has(meta.title){block(width:100%,below:8.7pt,sticky:true,text(size:16pt,weight:"bold",[ #meta.title#if main and has(s("abbreviations")){footnote([Abbreviations: #s("abbreviations")])}]))}
    if au.len()>0{
      block(width:100%,below:8.7pt,au.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a in contacts{super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,below:4pt,[#super(numbering("a",i+1)) #u])}
      for a in au{
        if has(a.at("email",default:"")) or a in contacts{block(width:100%,below:4pt,[#if a in contacts{[*Corresponding author:* ]}#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("phone",default:"")){[, Tel.: #a.phone]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("orcid",default:"")){[, ORCID: #a.orcid]}])}
      }
      if has(g("correspondence_address")){block([*Postal address:* #g("correspondence_address")])}
      if has(g("fax")){block([*Fax:* #g("fax")])}
    }
    if main and not has(meta.title) and has(s("abbreviations")){[Abbreviations#footnote(s("abbreviations"))];parbreak()}
    if main and has(g("running_title")){block([*Running title:* #g("running_title")])}
    if main and has(g("word_count")){block([*Word count:* #g("word_count")])}
  }
  let contents()={
    let body=s("body")
    let nodes=body.at("children",default:if has(body){(body,)}else{()})
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(e.body.at("text",default:"")) in ("materials and methods","methods","material and methods","methodology"))
    if has(safe("ethics-approval")){
      if method!=none{
        let next=nodes.enumerate().find(((i,e))=>i>method and e.func()==heading and e.depth==1)
        let stop=if next==none{nodes.len()}else{next.first()}
        nodes.slice(0,stop).join();heading(level:2)[Ethics approval];safe("ethics-approval");nodes.slice(stop).join()
      }else{body;heading[Materials and methods];heading(level:2)[Ethics approval];safe("ethics-approval")}
    }else{body}
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:20.7pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let statements()={
    sec("funding",[Funding],allow:named);sec("author-contributions",[CRediT authorship contribution statement],allow:named)
    paired("consent",[Consent for publication]);paired("competing-interests",[Declaration of competing interest]);paired("data-availability",[Data availability]);paired("ai-declaration",[Declaration of generative AI and AI-assisted technologies])
    sec("acknowledgements",[Acknowledgments],allow:named)
  }
  let cover()={title();if has(g("article_type")){block([*Article type:* #g("article_type")])};sec("cover-letter",[Cover letter],allow:named);sec("related-work",[Related manuscripts],allow:named);sec("suggested-reviewers",[Suggested reviewers],allow:named)}
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1");sec("supplementary",[Supplementary material]);sec("supplementary-caption",[Supplementary captions])
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body,after:[])=context {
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
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions;v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let render-appendix() = {
      if has(s("appendix")) {
        let ap=s("appendix")
        let pieces=if ap.has("children"){ap.children}else{(ap,)}
        let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
        for i in range(calc.max(1,starts.len())) {
          let letter=numbering("A",i+1)
          let start=if i==0{0}else{starts.at(i)}
          let stop=starts.at(i+1,default:pieces.len())
          counter(heading).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(figure.where(kind:image)).update(0)
          counter(math.equation).update(0)
          {
            set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
            show heading.where(level:1): h=>block(width:100%,above:20.7pt,below:8.7pt,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
            show figure.where(kind:table): set figure(numbering:n=>numbering("A.1",i+1,n))
            show figure.where(kind:image): set figure(numbering:n=>numbering("A.1",i+1,n))
            set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
            if starts.len()==0{heading(level:1,[Appendix])}
            pieces.slice(start,stop).join()
          }
        }
      }
  }
  let capture(content,only:false)={
    show figure.where(kind:image):set figure(alt:"Figure supplied separately") if not only
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<export-art>])
      if not only{block(width:100%,[#f.supplement #n appears at the end of the manuscript.])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<export-art>]);if not only{block([Table appears at the end of the manuscript.])}}
    if only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,legends:false,caption:true)=context{
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
    if legends and items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
      if not legends and (i>0 or mode=="revision"){pagebreak(weak:true)}
      if kind==table{if cap!=none{block(width:100%,below:6pt,sticky:true,cap)};table-body(x.body)}
      else if not legends{align(center,x.body);if caption and cap!=none{block(width:100%,above:6pt,cap)}else if x.n!=none{block(width:100%,above:6pt,align(center,[#x.supplement #x.n]))}}
      else if cap!=none{block(width:100%,above:6pt,cap)}
      if x.note!=none and (kind==table or legends or caption){x.note}
      if x.translated!=none and (kind==table or legends or caption){x.translated}
      if not legends{x.footnotes}
    }
  }
  if mode in ("figures","tables","legends"){
    set page(numbering:none)
    set footnote.entry(separator:none)
    capture({contents();render-appendix()},only:true)
    if mode=="legends"{replay(image,legends:true);sec("figure-legends",[Additional figure legends])}
    else{replay(if mode=="tables"{table}else{image})}
    return
  }
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{supplement();return}
  title()
  sec("abstract",[Abstract])
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  if has(s("nomenclature")){pagebreak(weak:true);sec("nomenclature",[Nomenclature])}
  if mode=="revision"{capture({contents();render-appendix()})}else{contents();render-appendix()}
  statements()
  refs()
  if mode=="revision"{replay(table);replay(image,legends:true);sec("figure-legends",[Additional figure legends]);replay(image,caption:false)}else{sec("figure-legends",[Additional figure legends])}
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);cover()}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block([Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}
