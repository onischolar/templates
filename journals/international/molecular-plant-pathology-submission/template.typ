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
  let corresponding=authors.find(a=>a.at("corresponding",default:false))
  if corresponding==none{corresponding=authors.find(a=>has(a.at("email",default:"")))}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if g("line_numbers",d:false) and mode in ("main","preview")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      block(width:100%,below:8pt,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}#if corresponding!=none and a.name==corresponding.name{super("*")}#if has(a.at("present_address",default:"")){h(2pt);footnote([Present address: #a.present_address])}]).join(", "))
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("email",default:"")) or has(a.at("orcid",default:"")){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}])
        }
      }
      if corresponding!=none{[*Corresponding author:* #corresponding.name];parbreak()}
    }
    if has(g("short_title")){[*Running title:* #g("short_title")];parbreak()}
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if has(g("word_count")){block([*Word count:* #g("word_count")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  let statements()={
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("competing-interests"))){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      if has(s("funding")){parbreak();s("funding")}
      if has(s("competing-interests")){parbreak();[*Conflict of interest:* #s("competing-interests")]}
    }
    if named{section("author-contributions",[Author contributions])}
    if not named{section("competing-interests-blind",[Conflict of interest])}
    for (k,title) in (("data-availability",[Data availability statement]),("ethics-statement",[Ethics statement])){
      section(if named{k}else{k+"-blind"},title)
    }
  }
  let front()={
    section("abstract",[Abstract])

  }
  let main-body()={

    let ordered=(("introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("experimental-procedures",[Experimental procedures]))
    let ks=ordered.map(x=>x.first())
    let match-head(h)=if h==none{()}else{
      let v=lower(h.body.at("text",default:""))
      if v == "results and discussion"{("results","discussion")}
      else{
        let aliases=(introduction:"introduction",methods:"experimental-procedures","materials and methods":"experimental-procedures","experimental procedures":"experimental-procedures","experimental-procedures":"experimental-procedures",discussion:"discussion")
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
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<mpp-art>])
      if not source-only{notice([#f.supplement #n is supplied separately.])}
    }
    show table:t=>{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<mpp-art>]);if not source-only{notice([Table supplied separately.])}}
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<mpp-art>]);if not source-only{notice([Figure supplied separately.])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mpp-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("mpp-table-note").update(0)
    {
      show footnote:f=>{
        counter("mpp-table-note").step()
        context{
          let mark=numbering("a",counter("mpp-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<mpp-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<mpp-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    let items=query(<mpp-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n.* #x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if x.n!=none and x.title!=none{
            set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
            oni-figure(x.body,kind:image,caption:x.title)
          }else{align(center,x.body)}
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  show footnote.entry:e=>context{if not query(<mpp-hidden-note>).any(m=>m.value==e.note.location()) and not query(<mpp-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary material])
  }
  let appendix()={
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    section("appendix",[Appendix])
  }
  if mode=="figures" or mode=="tables"{set footnote.entry(separator:none);capture-art(contents(),source-only:true);deferred(if mode=="tables"{table}else{image});return}
  if mode=="supplement"{title();appendix();supplement();return}
  if mode=="graphical-abstract"{set page(width:50mm,height:60mm,margin:0pt,numbering:none);show figure.where(kind:image):f=>f.body;show image:set image(width:50mm,height:60mm,fit:"contain");s("graphical-abstract");return}
  if mode=="graphical-abstract-text"{title();if named{if authors.len()>0{block(authors.map(a=>[#a.name#if corresponding!=none and a.name==corresponding.name{super("*")}]).join(", "))};section("graphical-abstract-text",[Graphical abstract summary])};return}
  if mode=="cover-letter"{title();if named{title-details();s("cover-letter")};return}
  title()
  if named{title-details()}
  if ("abstract","body","introduction","results","discussion","experimental-procedures").any(k=>has(s(k))){pagebreak(weak:true)}
  if mode=="main"{capture-art(contents())}else{contents()}
  statements()
  refs()
  section("supporting-note",[Supporting information legends])
  if mode=="main"{deferred(image,legends:true)}
  section("figure-legends",[Additional figure legends])
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if mode=="preview"{
    if has(s("appendix")) or has-si{pagebreak(weak:true);appendix();supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical abstract])}
    if named and has(s("graphical-abstract-text")){section("graphical-abstract-text",[Graphical abstract summary])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if has(s("appendix")) or has-si{notice([Supporting information is supplied separately.])}
    if has(s("graphical-abstract")) or (named and has(s("graphical-abstract-text"))){notice([The graphical abstract is supplied separately after acceptance.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
}
