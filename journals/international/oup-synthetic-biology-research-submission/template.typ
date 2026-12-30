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
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"bold",size:12pt,style:"italic")
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:12pt)
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:12pt,style:"italic",t))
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

  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1.5em)}
    else{s("bib_manual")}
  }
  let safe(k,label)=section(if named{k}else{k+"-blind"},label)
  let statements()={
    heading(numbering:none)[Material Availability Statement]
    s(if named{"material-availability"}else{"material-availability-blind"})
    heading(numbering:none)[Data Availability Statement]
    s(if named{"data-availability"}else{"data-availability-blind"})
    safe("ethics-statement",[Ethics statement])
    if named{section("acknowledgements",[Acknowledgements]);section("author-contributions",[Author contributions]);section("funding",[Funding])}
    heading(numbering:none)[Conflict of interest]
    let coi=s(if named{"competing-interests"}else{"competing-interests-blind"})
    if has(coi){coi}else if g("no_conflict",d:false){[No potential conflict of interest was reported by the authors.]}
  }
  let front()={
    section("abstract",[Abstract])
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let main-body()={

    set par(first-line-indent:(amount:1.25cm,all:true))
    let ordered=(("introduction",[Introduction]),("methods",[Materials and methods]),("results",[Results]),("discussion",[Discussion]))
    let ks=ordered.map(x=>x.first())
    let match-head(h)=if h==none{()}else{
      let v=lower(h.body.at("text",default:""))
      if v == "results and discussion"{("results","discussion")}
      else{
        let aliases=(introduction:"introduction",methods:"methods","materials and methods":"methods",discussion:"discussion")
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
        for (k,label) in ordered.slice(0,at){if k not in represented and k not in emitted and has(s(k)){heading(label);s(k);parbreak();emitted.push(k)}}
      }
      if gr.head!=none{gr.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      gr.items.join()
      emitted+=matched
      parbreak()
    }
    for (k,label) in ordered{if k not in emitted and has(s(k)){heading(label);s(k);parbreak()}}

  }
  let contents()={front();if has(s("body")) or ("introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)};main-body();s("tables");s("figures")}
  let capture-art(content,source-only:false)={
    show figure.where(kind:image): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<synbio-art>])
      if not source-only{notice([#f.supplement #n is supplied separately.])}
    }
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<synbio-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect,table,figure.where(kind:table)):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<synbio-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let meaningful-alt(c,title)={
    let walk(v)=if v==none{()}else{
      let a=v.at("alt",default:none)
      let own=if a not in (none,"",[],[ ]){(a,)}else{()}
      own+v.at("children",default:()).map(walk).flatten()+walk(v.at("body",default:none))+walk(v.at("child",default:none))
    }
    walk(c).filter(v=>v!=title and v!=title.at("text",default:"")).dedup()
  }
  let alt-line(x)={
    let valid=x.alt not in (none,"",[],[ ]) and x.alt!=x.title and x.alt!=(if x.title==none{""}else{x.title.at("text",default:"")})
    let alts=if valid{(x.alt,)}else{meaningful-alt(x.body,if x.title==none{[]}else{x.title})}
    block(width:100%,above:4pt,align(left,[*Alt text:* #if alts.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{alts.join("; ")}]))
  }
  show figure.where(kind:image):f=>{
    if mode in ("main","preview"){
      let p=oni-parts(f)
      let ttl=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      let x=(title:ttl,alt:f.at("alt",default:none),body:if p==none{f.body}else{p.body})
      show figure.caption:c=>block(width:100%,{c;alt-line(x)})
      f
    }else{f}
  }
  let deferred(k,legends:false)=context{
    let items=query(<synbio-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[*#x.supplement #x.n.* #x.title]);alt-line(x);if x.note!=none{x.note};if x.translated!=none{x.translated}}else{alt-line(x)}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0{pagebreak(weak:true)}
        let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
        if x.n!=none and x.title!=none{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          oni-figure(x.body,kind:image,caption:x.title)
        }else{align(center,x.body)}
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  show footnote.entry:e=>context{if not query(<synbio-hidden-note>).any(m=>m.value==e.note.location()){e}}
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("appendix",[Appendix])
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary material])
  }
  if mode=="figures"{set footnote.entry(separator:none);capture-art(contents(),source-only:true);deferred(image);return}
  if mode=="supplement"{title();supplement();return}
  if mode=="graphical-abstract"{set page(width:127mm,height:50.8mm,margin:0pt,numbering:none);show figure.where(kind:image):f=>f.body;show image:set image(width:127mm,height:50.8mm,fit:"contain");s("graphical-abstract");return}
  if mode=="cover-letter"{title();if named{title-details();s("cover-letter")};return}
  title()
  if named{title-details()}
  if has(s("abstract")) or has(s("body")) or ("introduction","methods","results","discussion").any(k=>has(s(k))){pagebreak(weak:true)}
  if mode=="revision"{capture-art(contents())}else{contents()}
  statements()
  refs()
  if mode=="revision"{deferred(image,legends:true)}
  section("figure-legends",[Additional figure legends])
  let has-si=has(s("appendix")) or has(s("supporting-information")) or has(s("supplementary"))
  if mode=="preview"{
    if has-si{pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")){pagebreak(weak:true);section("graphical-abstract",[Graphical abstract])}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if has-si{notice([Online supplementary material is supplied separately.])}
    if has(s("graphical-abstract")){notice([The graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
}
