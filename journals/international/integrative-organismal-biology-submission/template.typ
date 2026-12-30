#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right,
    header:context if counter(page).get().first()>1 and named and has(g("running_title")){align(right,text(size:10pt,g("running_title")))})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","preview")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set block(above:10pt,below:15.6pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  set figure(gap:6pt)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[ ])
  show figure.caption:c=>context{
    let mark=if c.numbering==none{[]}else{strong[#c.supplement #c.counter.display(c.numbering)]}
    block(width:100%,sticky:c.kind==table,[#mark#if mark!=[]{[ ]}#c.body])
  }
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,strong(meta.title))}
  let titlepage()={
    title()
    if named{
      if has(g("running_title")){block([Running title: #g("running_title")])}
      if authors.len()>0{
        block(authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
        if authors.filter(a=>a.at("equal_contribution",default:false)).len()>1{block([These authors contributed equally to this work: #authors.filter(a=>a.at("equal_contribution",default:false)).map(a=>a.name).join(", ").])}
        for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
        for a in authors{
          if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #a.email]}])}
          else if has(a.at("email",default:"")){block([#a.name: #a.email])}
          for (k,l) in (("orcid","ORCID"),("present_address","Present address"),("note","Author note")){
            if has(a.at(k,default:"")){block([#a.name — #l: #a.at(k)])}
          }
        }
      }
      for (k,l) in (("correspondence_address","Correspondence address"),("telephone","Telephone"),("fax","Fax")){
        if has(g(k)){block([#l: #g(k)])}
      }
      s("author-note")
    }
  }
  let front()={
    if has(s("abstract")){block([*Synopsis* #s("abstract")]);parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let statements()={
    if named{sec("funding",[Funding]);sec("acknowledgements",[Acknowledgments]);sec("author-contributions",[Author contributions])}
    heading(numbering:none)[Data availability statement]
    if has(s(if named{"data-availability"}else{"data-availability-blind"})){s(if named{"data-availability"}else{"data-availability-blind"});parbreak()}
    heading(numbering:none)[Conflict of interest]
    let co=s(if named{"competing-interests"}else{"competing-interests-blind"})
    if has(co){co;parbreak()}else if g("no_conflicts",d:false){[None declared.];parbreak()}
    sec(if named{"ethics"}else{"ethics-blind"},[Ethics statement])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let alt-line(body,cap)={
    let alts=image-alt(body).filter(a=>has(a) and a!=number-text(cap))
    block(width:100%,above:15.6pt,[*Alt text:* #if alts.len()>0{alts.join("; ")}else{[Provide a description of the figure for accessibility.]}])
  }
  show figure.where(kind:image):f=>context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let body=if p==none{f.body}else{p.body}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    pdf.artifact([#metadata((n:n,supp:f.supplement,body:body,cap:cap,note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<iob-art>])
    if mode=="figures"{}else if f.caption==none{f;alt-line(body,cap)}else{show figure.caption:c=>[#c #alt-line(body,cap)];f}
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    if has(s("appendix")) or has(s("supplementary")){heading(numbering:none)[Supplementary material];s("appendix");parbreak();s("supplementary")}
    sec("supporting-information",[Supporting information])
  }
  let research-body()={
    let body=s("body")
    let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
    if not has(s(key)){body;return}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let i=nodes.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
    if i==none{body;sec(key,[Acknowledgments — AI disclosure])}
    else{
      let depth=nodes.at(i).at("depth",default:1)
      let b=range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:1)<=depth)
      let end=if b==none{nodes.len()}else{b}
      nodes.slice(0,end).join()
      block(sticky:true,strong([AI disclosure]));s(key);parbreak()
      nodes.slice(end).join()
    }
  }
  let content()={front();research-body();s("tables");s("figures");sec("model-legends",[Model legends])}
  let graphical()={set figure(numbering:none);s("graphical-abstract");sec("video-abstract-legend",[Video abstract legend])}

  if mode=="title-page"{titlepage();front();if named{statements()};return}
  if mode=="graphical-abstract"{set page(paper:"us-letter",flipped:true,margin:15mm,numbering:none,header:none);graphical();return}
  if mode=="cover-letter"{if named{titlepage();s("cover-letter");sec("ai-declaration",[AI disclosure])};return}
  if mode=="supplement"{title();supplement();refs();return}
  if mode=="figures"{
    set footnote.entry(separator:none)
    show footnote.entry:none
    {
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect,table):none
      show figure.where(kind:table):none
      show footnote:none
      pdf.artifact({content();supplement()})
    }
    context for (i,x) in query(<iob-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,x.body)
      if has(x.cap){block([*#x.supp #x.n* #x.cap])}
      alt-line(x.body,x.cap);x.note;x.footnotes
    }
    return
  }
  titlepage()
  content();statements();refs()
  let si=("appendix","supplementary","supporting-information").any(k=>has(s(k)))
  if mode=="preview"{
    if si{pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")) or has(s("video-abstract-legend")){pagebreak(weak:true);graphical()}
    if named{sec("cover-letter",[Cover letter])}
  }else{
    if si{block(emph([Supplementary material is supplied separately.]))}
    if has(s("graphical-abstract")) or has(s("video-abstract-legend")){block(emph([The multimedia abstract is supplied separately.]))}
    if named and has(s("cover-letter")){block(emph([The cover letter is supplied separately.]))}
  }
}
