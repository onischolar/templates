#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>[#h(.5in)#strong[#it.body.] ]
  show heading.where(level:5):it=>[#h(.5in)#strong(emph([#it.body.])) ]
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>context block(width:100%,sticky:c.position==top,align(left,{set par(first-line-indent:0pt);if c.numbering!=none{strong([#c.supplement #c.counter.display(c.numbering)]);linebreak()};emph(c.body)}))
  set table(stroke:none,inset:(x:4pt,y:5pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set figure(gap:6pt)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let people()=if named{
    set par(first-line-indent:0pt)
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", ")))
      for (i,u) in orgs.enumerate(){block(width:100%,align(center,[#super(str(i+1)) #u]))}
      for a in authors{
        for (k,label) in (("email","Email"),("orcid","ORCID"),("present_address","Present address"),("address","Address"),("phone","Phone")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
      section("author-note",[Author note])
    }
  }
  let statement(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if named{
      section("acknowledgements",[Acknowledgements])
      section("funding",[Financial support])
      section("author-contributions",[Author contributions])
    }
    heading(numbering:none)[Competing interests]
    if has(safe("competing-interests")){safe("competing-interests");parbreak()}
    else if g("no_competing_interests",d:false){[The author(s) declare none.];parbreak()}
    statement("data-availability",[Data availability])
    statement("ethics",[Ethical standards])
    statement("ai-declaration",[AI use in writing])
  }
  let front()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let body()={
    let c=s("body")
    let v=if has(c){c.at("children",default:(c,))}else{()}
    let ai=safe("ai-methods")
    let methods=s("methods")
    if not has(ai) and not has(methods){oni-run-in-headings(c);return}
    let idx=v.position(x=>x.func()==heading and lower(number-text(x.body)).contains("method"))
    if idx==none{oni-run-in-headings(c);if has(methods){section("methods",[Methods])};if has(ai){heading(level:2,numbering:none)[AI use in methodology];ai}}
    else{
      let depth=v.at(idx).at("depth",default:1)
      let j=range(idx+1,v.len()).find(j=>v.at(j).func()==heading and v.at(j).at("depth",default:1)<=depth)
      let end=if j==none{v.len()}else{j}
      oni-run-in-headings(v.slice(0,end).join())
      if has(methods){methods;parbreak()}
      if has(ai){heading(level:2,numbering:none)[AI use in methodology];ai;parbreak()}
      oni-run-in-headings(v.slice(end).join())
    }
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,[#strong[Appendix #counter(heading).display("A")]#linebreak()#strong(h.body)])}
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let supplement()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supplementary",[Supplementary material])
    section("supporting-information",[Supporting information])
  }
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let alt-capture(content)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let c=if p==none{f.body}else{p.body}
      let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let vals=alt-values(c).filter(a=>has(a) and a!=number-text(cap))
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((num:n,cap:cap,vals:vals))<aral-alt>])
    }
    show table:none
    show footnote:none
    show selector(text).or(heading,list,enum,math.equation,ref,raw,quote,parbreak,pagebreak):none
    pdf.artifact(content)
  }
  if mode=="title-page"{title();people();if named{declarations()};return}
  if mode=="cover-letter"{if named{title();people();s("cover-letter")};return}
  if mode=="supplement"{title();supplement();return}
  if mode=="accessibility"{
    set footnote.entry(separator:none)
    show footnote.entry:none
    title()
    heading(numbering:none)[Image descriptions]
    alt-capture({s("abstract");s("body");s("methods");s("figures");appendix();supplement()})
    context for x in query(<aral-alt>).map(q=>q.value){
      block(width:100%,above:8pt,[#strong[Figure #x.num] #x.cap]);if x.vals.len()>0{x.vals.join("; ")}else{[Image description not provided.]};parbreak()
    }
    section("accessibility-descriptions",[Additional accessibility descriptions])
    return
  }
  title()
  if named{people()}
  front();body();s("tables");s("figures");section("figure-legends",[Figure legends])
  declarations();refs()
  appendix()
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);supplement()}
    section("accessibility-descriptions",[Additional accessibility descriptions])
    if named{section("cover-letter",[Cover letter])}
  }else{
    if has(s("supplementary")) or has(s("supporting-information")){block(emph([Supplementary material is supplied separately.]))}
    if has(s("accessibility-descriptions")){block(emph([Additional accessibility descriptions are supplied separately.]))}
  }
}
