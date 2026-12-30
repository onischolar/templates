#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{let cap={p.words;p.captions};if p.above{cap;p.body}else{p.body;cap};if p.note!=none{block(above:6pt,align(left,p.note))};p.footnotes})
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affiliations=authors.map(units).flatten().dedup()
  let corresponding=authors.find(a=>a.at("corresponding",default:false))
  if corresponding==none{corresponding=authors.find(a=>has(a.at("email",default:"")))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:27.6pt,justify:false)
  
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if g("line_numbers",d:true) and mode in ("main","title-page","preview")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(weight:"regular",style:"italic",size:12pt)
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(left,c))
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){if k in ("introduction","methods","results","discussion","conclusions"){heading(title)}else{heading(numbering:none,title)}}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      let moved=authors.filter(a=>has(a.at("present_address",default:"")))
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1)).join(","))}#if corresponding!=none and a.name==corresponding.name{super("*")}#if has(a.at("present_address",default:"")){h(2pt);super(str(moved.position(x=>x==a)+1))}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if corresponding!=none{[*Corresponding author:* #corresponding.name];parbreak()}
      for (i,a) in moved.enumerate(){block([#super(str(i+1)) Present address — #a.name: #a.present_address])}
    }

  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let conflict()={
    let coi=if named{"competing-interests"}else{"competing-interests-blind"}
    if has(s(coi)){section(coi,[Competing interests])}
    else if g("no_conflict",d:false){heading(numbering:none)[Competing interests];[The authors declare none.]}
  }
  let statements()={
    if named{
      section("acknowledgements",[Acknowledgements])
      section("author-contributions",[Authorship])
      if has(s("funding")){section("funding",[Financial support])}
      else if g("no_funding",d:false){heading(numbering:none)[Financial support];[This research received no specific grant from any funding agency, commercial or not-for-profit sectors.]}
    }
    for (k,l) in (("data-availability",[Data availability]),("ethics-statement",[Ethics statement]),("ai-declaration",[AI declaration])){section(if named{k}else{k+"-blind"},l)}
  }
  let front()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join("; ")])}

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
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    for gr in groups{
      let matched=match-head(gr.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>ks.position(v=>v==k)))
        for (k,label) in ordered.slice(0,at){if k not in represented and k not in emitted and has(s(k)){section(k,label);emitted.push(k)}}
      }
      if gr.head!=none{gr.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      gr.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,label) in ordered{if k not in emitted and has(s(k)){section(k,label)}}

  }
  let contents()={front();main-body();s("tables");s("figures")}
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<ahrr-art>])
      if not source-only{notice([#f.supplement #n appears at the end of the manuscript.])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<ahrr-art>]);if not source-only{notice([Table appears at the end of the manuscript.])}}
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<ahrr-art>]);if not source-only{notice([Figure appears at the end of the manuscript.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ahrr-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("ahrr-table-note").update(0)
    {
      show footnote:f=>{
        counter("ahrr-table-note").step()
        context{
          let mark=numbering("a",counter("ahrr-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ahrr-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<ahrr-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    let items=query(<ahrr-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n.* #x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode=="main"{pagebreak(weak:true)}
        let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if mode!="main" and x.n!=none and x.title!=none{
            set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
            oni-figure(x.body,kind:image,caption:x.title)
          }else{align(center,x.body)}
        }
        if mode!="main" and x.note!=none and k!=table{x.note}
        if (mode!="main" or k==table) and x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  show footnote.entry:f=>context{if not query(<ahrr-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<ahrr-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supporting-information",[Supporting information])
  }
  let appendix()={
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first()).]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    let nodes=doc.at("children",default:(doc,))
    let idx=0
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading(numbering:none)[Appendix A];counter(heading).update(1);idx=1}
    for e in nodes{
      if e.func()==heading and e.depth==1{
        idx+=1
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        e
      }else{
        let letter=calc.max(1,idx)
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A.1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A.1",letter,n))])
        e
      }
    }
  }
  if mode in ("figures","tables","captions"){set footnote.entry(separator:none);capture-art(contents(),source-only:true);deferred(if mode=="tables"{table}else{image},legends:mode=="captions");if mode=="captions"{section("figure-legends",[Additional figure legends])};return}
  if mode=="supplement"{title();appendix();supplement();return}
  if mode=="cover-letter"{title();if named{title-details();s("cover-letter")};return}
  title()
  if named{title-details();if has(g("running_title")){block(width:100%,[*Running title:* #g("running_title")])}}
  conflict()
  if mode=="title-page"{front();return}
  if mode=="main"{capture-art(front());if has(s("body")) or ("introduction","methods","results","discussion","conclusions").any(k=>has(s(k))){pagebreak(weak:true)};capture-art({main-body();s("tables");s("figures")})}
  else{front();if has(s("body")) or ("introduction","methods","results","discussion","conclusions").any(k=>has(s(k))){pagebreak(weak:true)};main-body();s("tables");s("figures")}
  statements()
  refs()
  if mode=="preview"{
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has(s("supporting-information")){pagebreak(weak:true);supplement()}
  }else{
    if has(s("appendix")){notice([Appendix material is supplied separately as supplementary information.])}
    if has(s("supporting-information")){notice([Supporting information is supplied separately.])}
  }
  if named and has(s("cover-letter")){if mode=="preview"{pagebreak(weak:true);section("cover-letter",[Cover letter])}else{notice([The cover letter is supplied separately.])}}
  if mode=="main"{
    deferred(table)
    context{if query(<ahrr-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);deferred(image,legends:true);section("figure-legends",[Additional figure legends]);deferred(image)}}
  }else{section("figure-legends",[Additional figure legends])}
}
