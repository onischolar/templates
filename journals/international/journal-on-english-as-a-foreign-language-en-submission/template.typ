#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in ("",none,(),[])
  let part=get("output_part",d:"preview")
  let blind=get("is_blind")==true or part=="anonymous"
  let authors=if blind{()}else{get("authors",d:())}
  let name(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=authors.map(own).flatten()
  let keys=units.map(u=>u.name).dedup()
  let title()=block(width:100%,sticky:true,below:12pt,text(size:14pt,weight:"bold",meta.title))
  let mark(t)=block(width:100%,sticky:true,above:11pt,below:2pt,strong(t))
  let showval(t,v)=if has(v){mark(t);v;parbreak()}
  let email(a)=a.at("email",default:"")
  let correspond=authors.filter(a=>a.at("corresponding",default:false)==true and has(email(a)))
  let lead=1.8pt
  set page(paper:"a4",margin:3cm,header:none,footer:none)
  set document(title:meta.title,author:authors.map(name))
  set text(font:("Palatino Linotype",)+latin-serif,lang:"en",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:0pt)
  if not blind and part!="anonymous" and authors.len()>0{
    set par(justify:false)
    title()
    for a in authors{
      let ks=own(a).map(u=>u.name).dedup()
      [#text(size:11pt,weight:"bold",name(a))#if keys.len()>1 and ks.len()>0{super(ks.map(k=>str(keys.position(x=>x==k)+1)).join(","))}#if correspond.contains(a){super([\*])}]
      linebreak()
    }
    for (i,k) in keys.enumerate(){
      let u=units.find(x=>x.name==k and has(x.at("name_en",default:"")))
      text(size:11pt,style:"italic",[
        #if keys.len()>1{super(str(i+1));h(.18em)}#if u!=none{u.name_en}else{k}
      ])
      linebreak()
    }
    for a in correspond{
      text(size:11pt,[\* Email: #link("mailto:"+email(a),email(a))])
      linebreak()
    }
    showval("Author note",get("author_note"))
    showval("Acknowledgements",slots.at("acknowledgements",default:none))
    showval("Funding",get("funding_statement"))
    showval("Disclosure statement",get("conflict_statement"))
    let os=authors.filter(a=>has(a.at("orcid",default:"")))
    if os.len()>0{
      mark("ORCID")
      for a in os{
        let o=a.orcid
        let url=if o.starts-with("https://orcid.org/"){o}else{"https://orcid.org/"+o}
        [#emph(name(a)): #link(url,url)]
        parbreak()
      }
    }
    if part!="title"{pagebreak()}
  }
  if part!="title" or blind{
    title()
    showval("Abstract",slots.at("abstract",default:none))
    let kw=get("keywords_list",d:())
    if kw.len()>0{block(width:100%,above:6pt,below:6pt,[#strong[Keywords:] #kw.sorted(key:lower).join(", ")])}
    set heading(numbering:none)
    show heading:e=>{
      if e.level>=4{[#text(size:12pt,style:"italic",e.body)#text(size:12pt)[.]#h(.33em)]}
      else{
        block(width:100%,above:12pt,below:3pt,sticky:true,
          text(size:12pt,weight:if e.level<=2{"bold"}else{"regular"},style:if e.level>=2{"italic"}else{"normal"},e.body))
      }
    }
    set figure(placement:none,gap:3pt)
    show figure:it=>align(left,it)
    set figure.caption(position:top)
    show figure.caption:it=>text(size:11pt,it)
    set table(stroke:(x:none,y:.4pt),inset:4pt)
    let run(c)={
      let xs=if c.has("children"){c.children}else{(c,)}
      let after=false
      for x in xs{
        let soft=after and x.func()==parbreak
        let inline=x.func()==heading and (if x.has("level"){x.level}else if x.has("depth"){x.depth}else{1})>=4
        if inline{parbreak()}
        if not soft{x}
        after=inline
      }
    }
    {
      set par(first-line-indent:21.3pt)
      show heading:set par(first-line-indent:0pt)
      show figure.caption:set par(first-line-indent:0pt)
      show table:set par(first-line-indent:0pt)
      run(slots.body)
    }
    showval("Acknowledgements",get("anonymous_acknowledgements"))
    showval("Funding",get("anonymous_funding"))
    showval("Disclosure statement",get("anonymous_conflict"))
    let refs=slots.at("bib_entries",default:())
    if refs.len()>0 or has(slots.at("bib_manual",default:none)){
      mark("References")
      (slots.at("bib_manual", default: none));if refs.len()>0{oni-bib-default(mode:"hanging",entries:refs,hanging-indent:.5in,leading:lead,entry-spacing:lead)}
    }
    if has(slots.at("appendix",default:none)){
      set par(first-line-indent:21.3pt)
      show heading:set par(first-line-indent:0pt)
      show figure.caption:set par(first-line-indent:0pt)
      show table:set par(first-line-indent:0pt)
      run(slots.appendix)
    }
  }
}
