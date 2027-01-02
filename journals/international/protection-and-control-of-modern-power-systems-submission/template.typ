#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let review-anonymous = meta.is_blind
  let slots = if review-anonymous {
    let result = slots
    for (original, safe) in (("data-availability", "data-availability-blind"), ("ai-declaration", "ai-declaration-blind")) {
      if original in result { let _ = result.remove(original) }
      if safe in result { result.insert(original, result.at(safe)) }
    }
    result
  } else { slots }
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let front-font=latin-serif
  let word=g("layout",d:"word")=="word"
  let body-size=if word{10.5pt}else{10pt}
  let summary-size=if word{9.5pt}else{9pt}
  let body-leading=if word{1.6pt}else{2pt}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let native-notes(a)=((a.at("present_address",default:""),"Present address"),(a.at("note",default:""),"Author note")).filter(((v,_))=>has(v))
  let nums(..args)={
    let n=args.pos()
    if n.len()==1{numbering("I.",n.last())}
    else if n.len()==2{numbering("A.",n.last())}
    else if n.len()==3{numbering("1)",n.last())}
    else{numbering("a)",n.last())}
  }
  let section(k,t)={
    if has(s(k)){
      heading(numbering:none,t)
      s(k)
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:summary-size,leading:body-leading,entry-spacing:0pt,hanging-indent:22pt)}else{s("bib_manual")}
    }
  }
  let notice(t)=block(width:100%,above:5pt,below:4pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(width:if word{210mm}else{8.5in},height:if word{285mm}else{11in},margin:if word{(x:20mm,top:25mm,bottom:20mm)}else{(x:49pt,y:55pt)},columns:2,numbering:none,header:context {set text(font:latin-serif,size:7.5pt);let n=counter(page).get().first();let running=if has(g("running_title")){g("running_title")}else{"Protection and Control of Modern Power Systems"};if calc.rem(n,2)==0{[#counter(page).display("1")#h(1fr)#upper(running)]}else{[#upper(running)#h(1fr)#counter(page).display("1")]}})
  set columns(gutter:if word{14.4pt}else{12pt})
  set text(font:latin-serif,size:body-size,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:body-leading,spacing:body-leading,justify:true,first-line-indent:(amount:10.2pt,all:true))
  set heading(numbering:nums)
  show heading:set text(size:body-size,weight:"regular")
  show heading:set block(width:100%,above:12pt,below:4pt,sticky:true)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):h=>align(center,smallcaps(h))
  show heading.where(level:2).or(heading.where(level:3)):set text(style:"italic")
  show heading.where(level:4):set text(style:"normal")
  set math.equation(numbering:"(1)")
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==math.equation and e.numbering!=none and r.supplement==auto{
      link(r.target,numbering(e.numbering,..counter(math.equation).at(e.location())))
    }else if e!=none and e.func()==figure and e.kind==table and e.numbering!=none and r.supplement==auto{
      link(r.target,[Table #numbering(e.numbering,..counter(figure.where(kind:table)).at(e.location()))])
    }else{r}
  }
  set figure(gap:5pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:image):set figure.caption(separator:[. #h(.45em)])
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table):set figure.caption(position:top,separator:linebreak())
  show figure.caption:set text(size:8pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show figure.caption.where(kind:table):set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show table:set text(size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set table(inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0{.25pt}else{none},bottom:if y==0{.25pt}else{none}))
  show table:it=>align(center,block(breakable:true,stroke:(bottom:.25pt),it))
  show raw:set text(font:mono-stack,size:.9em)
  show raw.where(block:true):oni-raw-block
  show quote.where(block:true):it=>block(inset:(x:2em),{it.body;if it.attribution!=none{align(right,[— #it.attribution])}})
  show footnote.entry:f=>context {if not query(<pcmp-inline-note>).any(m=>m.value==f.note.location()) and not query(<pcmp-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let inline-note(f)=context [ (#f.body)#metadata(f.location())<pcmp-inline-note>]
  let table-body(body)=context {
    let start=here()
    counter("pcmp-table-note").update(0)
    {show footnote:f=>{counter("pcmp-table-note").step();context{let mark=numbering("a",counter("pcmp-table-note").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<pcmp-table-note>]}};body}
    context {for m in query(selector(<pcmp-table-note>).after(start).before(here())){block(width:100%,above:3pt,text(size:8pt,[#super(m.value.mark) #m.value.body]))}}
  }
  show:oni-figures.with(layout:p=>{if p.kind==table{p.words;p.captions;table-body(p.body);if p.note!=none{block(width:100%,above:3pt,text(size:8pt,p.note))};p.footnotes}else{oni-figure-layout(p)}})
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:(amount:10.1pt,all:true),leading:1pt,spacing:1pt)
  let disclosures=(("data-availability",[Availability of data and materials]),("competing-interests",[Competing Interests]),("funding",[Funding]),("author-contributions",[Authors' contributions]),("acknowledgements",[Acknowledgments]))
  let bios()={s("biography");s("author-biographies")}
  let named-details()={
    for a in authors{
      let u=units(a)
      if u.len()>0 or has(a.at("email",default:"")){[#a.name#if a.at("corresponding",default:false){[ (corresponding author)]}#if u.len()>0{[ is with #u.join("; ")]}#if has(a.at("email",default:"")){[ (e-mail: #a.email)]}.];parbreak()}
      for (v,label) in native-notes(a){[#a.name — #label: #v];parbreak()}
    }
  }
  if mode=="title-page"{
    set page(paper:"a4",margin:(x:1.25in,y:1in),columns:1,numbering:none,header:none,footer:none)
    set text(size:10.5pt)
    set par(leading:2pt,spacing:5pt,justify:false,first-line-indent:0pt)
    if named and has(g("manuscript_id")){align(center,text(size:16pt,[Manuscript ID: #g("manuscript_id")]))}
    align(center,text(size:24pt,meta.title))
    if named{
      let places=authors.map(units).flatten().dedup()
      block(width:100%,above:12pt,below:12pt,align(center,text(size:15pt,authors.map(a=>{let mark=units(a).map(u=>str(places.position(x=>x==u)+1)).join(",");[#a.name#super(mark+if a.at("corresponding",default:false){"*"}else{""})]}).join(", ",last:", and "))))
      for (i,u) in places.enumerate(){block(text(size:14pt,[#super(str(i+1)) #u]))}
      for a in authors{if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(text(size:14pt,[#("*"). Corresponding author: #a.name. E-mail: #a.email]))};for (v,label) in native-notes(a){block(text(size:10.5pt,[#a.name — #label: #v]))}}
      if has(g("member_grade")){g("member_grade")}
      if has(g("paper_note")){g("paper_note")}
      s("author-note");s("contact-details")
      block(above:10pt,below:5pt,text(size:14pt,weight:"bold",[Declarations]))
      for (k,label) in disclosures {if has(s(k)){block(above:5pt,strong(label));s(k)}}
      if has(s("ai-declaration")){block(above:5pt,strong([Use of Artificial Intelligence]));s("ai-declaration")}
      if has(s("biography")) or has(s("author-biographies")){block(above:5pt,strong([Authors' information]));bios()}
    }
    return
  }
  if mode=="cover-letter"{
    set page(columns:1,margin:1in,numbering:none,header:none,footer:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    if has(meta.title){block(width:100%,below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named and has(s("cover-letter")){s("cover-letter")}
    return
  }
  if mode=="response-to-reviewers"{
    set page(columns:1,margin:1in,numbering:"1",header:none,footer:none)
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:6pt,justify:false)
    heading(numbering:none)[Response to Reviewers]
    if has(meta.title){block(width:100%,below:12pt,text(weight:"bold",meta.title))}
    if named and has(s("response-to-reviewers")){s("response-to-reviewers");refs()}
    return
  }
  if mode=="supplement"{
    set page(columns:1,header:none,footer:none,numbering:"1")
    if has(s("supplementary")){
      heading(numbering:none)[Supplementary Material]
      s("supplementary")
      refs()
    }
    return
  }
  if has(meta.title) or authors.len()>0{
    place(top,scope:"parent",float:true,clearance:18pt,block(width:100%,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      if has(meta.title){block(width:100%,below:10pt,align(center,text(font:front-font,size:24pt,meta.title)))}
      if authors.len()>0{
        block(width:100%,align(center,text(font:front-font,size:11pt,[
          #authors.map(a=>a.name).join(", ",last:" and ")#if has(g("member_grade")){[, #emph(g("member_grade"))]}
        ])))
      }else if not named{block(height:22pt)}
    }))
  }
  if named and (authors.any(a=>units(a).len()>0 or has(a.at("email",default:"")) or native-notes(a).len()>0) or has(g("paper_note")) or has(s("author-note")) or has(s("contact-details"))){
    footnote(numbering:n=>"",{if has(g("paper_note")){g("paper_note");parbreak()};if has(s("author-note")){s("author-note");parbreak()};if has(s("contact-details")){s("contact-details");parbreak()};named-details()})
    counter(footnote).update(0)
  }
  if has(s("abstract")){
    block(width:100%,above:3pt,below:6pt,{
      set par(first-line-indent:(amount:10.1pt,all:true))
      text(font:front-font,size:summary-size,weight:"bold",[#emph[Abstract]—#s("abstract")])
    })
  }
  if meta.keywords_list.len()>0{
    block(width:100%,below:6pt,text(font:front-font,size:summary-size,weight:"bold",[#emph[Index Terms]—#(meta.keywords_list.sorted(key: lower).join(", "))#if not meta.keywords_list.sorted(key:lower).last().ends-with("."){[.]}]))
  }
  section("nomenclature",[Nomenclature])
  {show footnote:inline-note;s("body");s("figures");s("tables")}
  if has(s("appendix")){
    let a=s("appendix")
    let nodes=if a.has("children"){a.children}else{(a,)}
    let majors=nodes.filter(x=>x.func()==heading and x.at("depth",default:x.at("level",default:1))==1)
    let multiple=majors.len()>1
    counter(heading).update(0)
    {
      set heading(numbering:if multiple{"A.1"}else{none},supplement:[Appendix])
      counter(math.equation).update(0)
      set math.equation(numbering:n=>[(A#n)])
      show footnote:inline-note
      show heading.where(level:1):h=>context{
        let n=counter(heading).at(h.location())
        block(width:100%,above:12pt,below:4pt,sticky:true,align(center,smallcaps([
          Appendix #if multiple{numbering("A",n.first())}else{[A]}
          #if h.body not in ([],[Appendix]){linebreak();h.body}
        ])))
      }
      if majors.len()==0{block(width:100%,above:12pt,below:4pt,sticky:true,align(center,smallcaps[Appendix A]))}
      let run=()
      let letter=1
      let started=false
      let flush(chunk,i)=if chunk.len()>0 {set math.equation(numbering:n=>[(#numbering("A",i)#n)]);chunk.join()}
      for node in nodes{
        if node.func()==heading and node.at("depth",default:node.at("level",default:1))==1{flush(run,letter);run=();if started{letter+=1};started=true;counter(math.equation).update(0)}
        run.push(node)
      }
      flush(run,letter)
    }
  }
  if mode=="preview" and named{
    section("acknowledgements",[Acknowledgment]);section("author-contributions",[Authors' Contributions]);section("funding",[Funding]);section("data-availability",[Availability of Data and Materials]);section("competing-interests",[Declarations — Competing Interests])
    if has(s("biography")) or has(s("author-biographies")){heading(numbering:none)[Authors' Information];bios()}
  }else{
    if not named{section("data-availability",[Availability of Data and Materials])}
    if named and (disclosures.any(x=>has(s(x.first()))) or has(s("biography")) or has(s("author-biographies"))){notice([Author declarations and information are provided on a separate title page.])}
  }
  section("ai-declaration",[Use of Artificial Intelligence])
  refs()
  if mode=="preview"{
    if has(s("supplementary")){pagebreak(weak:true);section("supplementary",[Supplementary Material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover Letter])}
    if has(s("response-to-reviewers")){pagebreak(weak:true);section("response-to-reviewers",[Response to Reviewers])}
  }else{
    if has(s("supplementary")){notice([Supplementary material: Not included in this manuscript.])}
    if named and has(s("cover-letter")){notice([Cover letter is a separate submission item.])}
    if has(s("response-to-reviewers")){notice([Response to Reviewers is a separate submission file.])}
  }
}
