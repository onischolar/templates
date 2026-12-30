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
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+right)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","preview")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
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
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt),align:left+top)
  show table:set par.line(numbering:none)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1)).join(","))}#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if (("email","orcid","address","phone","present_address").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}#if has(a.at("present_address",default:"")){[, Present address: #a.present_address]}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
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
    if has(safe("ethics")){statement("ethics",[Ethics statement])}
    if has(safe("data-availability")){statement("data-availability",[Data availability])}
    if has(safe("ai-declaration")){statement("ai-declaration",[AI use disclosure])}
    if (named and (has(s("acknowledgements")) or has(s("author-contributions")))) or has(safe("funding")) or has(safe("competing-interests")) or g("no_competing_interests",d:false){
      heading(numbering:none)[Acknowledgements]
      if named{ s("acknowledgements");if has(s("author-contributions")){block([*Author contributions:* #s("author-contributions")])}}
      if has(safe("funding")){block([*Funding:* #safe("funding")])}
      if has(safe("competing-interests")){block([*Conflicts of interest:* #safe("competing-interests")])}else if g("no_competing_interests",d:false){block([*Conflicts of interest:* None declared.])}
    }
  }
  let front()={
    if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    if has(s("nomenclature")){heading(numbering:none)[Nomenclature];s("nomenclature");parbreak()}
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
    let extra=has(safe("methods-ai"))
    let ethical()={if has(safe("methods-ai")){heading(level:2,numbering:none)[AI use in methods];safe("methods-ai");parbreak()}}
    let available(k)=has(s(k)) or (k=="methods" and extra)
    let emit(k,label)={
      if k=="methods"{heading(label);ethical();if has(s(k)){s(k)}}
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
  let table-body(body,note:none)=context{
    let start=here()
    counter("sel-table-note").update(0)
    {
      show footnote:f=>{
        counter("sel-table-note").step()
        context{
          let mark=numbering("a",counter("sel-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<sel-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context for m in query(selector(<sel-table-note>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context if not query(<sel-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<sel-hidden-note>).any(m=>m.value==f.note.location()){f}
  let art(doc,source-only:false,inline:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supp:f.supplement,body:body,title:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<sel-art>])
      if not source-only{
        if f.kind==image{if inline{f}else{block([*#f.supplement #n* #cap]);if p!=none{p.note;p.translated;p.footnotes}}}
        else{block([#f.supplement #n appears at the end of the manuscript.])}
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supp:[Table],body:t,title:none,note:none,translated:none,footnotes:none))<sel-art>#if not source-only{block([This table appears at the end of the manuscript.])}])
    if source-only{
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<sel-hidden-note>])}
      show footnote.entry:none
      pdf.artifact(doc)
    }else{doc}
  }
  let replay(kind)=context{
    set par.line(numbering:none)
    set par(leading:1.8pt,spacing:1.8pt)
    for (i,x) in query(<sel-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 or kind==table{pagebreak(weak:true)}
      if kind==table{
        if has(x.title){block(width:100%,sticky:true,[*#x.supp #x.n* #x.title])}
        table-body(x.body,note:x.note)
      }else{
        align(center,x.body)
        if has(x.title){block([*#x.supp #x.n* #x.title])}
        x.note
      }
      x.translated;x.footnotes
    }
  }
  let appendices()=if has(s("appendix")){
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:parts.len())
      for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
      {
        set figure(numbering:n=>[#letter#n])
        set math.equation(numbering:n=>[(#letter#n)])
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+ n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,[*Appendix #letter#if has(h.body){[. #h.body]}*])
        if cuts.len()==0{heading[Appendix]}
        parts.slice(start,stop).join()
      }
    }
  }
  let supplement()={section("supporting-description",[Supplementary read-me]);section("supporting-information",[Supporting information]);section("supplementary",[Supplementary material])}
  if mode=="figures"{art({front();contents();appendices()},source-only:true);replay(image);return}
  if mode=="highlights"{section("highlights",[Highlights]);return}
  if mode=="graphical-abstract"{s("graphical-abstract");return}
  if mode=="supplement"{title();supplement();return}
  if mode=="cover-letter"{if named{title();title-details();s("cover-letter");section("suggested-reviewers",[Suggested reviewers]);if has(g("telephone")){block([Telephone: #g("telephone")])};if has(g("fax")){block([Fax: #g("fax")])}};return}
  title()
  if named{title-details();if has(g("telephone")){block([Telephone: #g("telephone")])};if has(g("fax")){block([Fax: #g("fax")])}}
  if has(g("running_title")){block([*Running title:* #g("running_title")])}
  art({front();contents();appendices()},inline:mode=="preview")
  statements();refs();replay(table)
  if mode=="preview"{
    section("highlights",[Highlights]);section("graphical-abstract",[Graphical abstract]);supplement()
    if named{section("cover-letter",[Cover letter]);section("suggested-reviewers",[Suggested reviewers])}
  }else{
    if has(s("highlights")){notice([Highlights are supplied separately.])}
    if has(s("graphical-abstract")){notice([The graphical abstract is supplied separately.])}
    if has(s("supporting-description")) or has(s("supporting-information")) or has(s("supplementary")){notice([Supplementary material is supplied separately.])}
    if named and (has(s("cover-letter")) or has(s("suggested-reviewers"))){notice([The cover letter and reviewer suggestions are supplied separately.])}
  }
}
