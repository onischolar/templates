#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",hyphenate:false)
  set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set block(width:100%,above:15pt,below:8pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:12pt,style:"normal")
  show heading.where(level:3):set text(size:12pt,weight:"bold",style:"italic")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set table(align:left+top,inset:(x:4pt,y:3pt),stroke:(_,y)=>(top:if y==0{.6pt}else{none},bottom:if y==0{.5pt}else{none}))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set figure(gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table).or(figure.where(kind:image)):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set block(width:100%)
  set math.equation(numbering:"(1)")
  let title()=if has(meta.title){block(width:100%,below:14pt,sticky:true,align(center,text(size:16pt,weight:"bold",meta.title)))}
  let identity()=if named{
    if authors.len()>0{
      let degrees=str(g("author_degrees")).split(regex("\\s*;\\s*"))
      let by=authors.enumerate().map(pair=>{
        let (i,a)=pair
        let deg=degrees.at(i,default:"")
        let ids=units(a).map(u=>str(orgs.position(v=>v==u)+1))
        [#a.name#if has(deg){[, #deg]}#if ids.len()>0{super(ids.join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]
      }).join(", ")
      block(width:100%,below:8pt,align(center,by))
      for (i,u) in orgs.enumerate(){block(width:100%,below:3pt,[#super(str(i+1)) #u])}
      for a in authors{
        if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("email",default:"")){[, #a.email]}])}
        else if has(a.at("email",default:"")){block([#a.name: #a.email])}
        for (k,label) in (("orcid","ORCID"),("address","Address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #label: #a.at(k)])}
        }
      }
    }
    if has(s("author-note")){s("author-note");parbreak()}
    if has(s("group-authors")){block([*Collaborative author group:* #s("group-authors")])}
  }
  let part(k,label,allow:true,level:1)=if allow and has(s(k)){heading(numbering:none,level:level,label);s(k);parbreak()}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let front()={
    let groups=(("abstract-background",[Background and Objectives]),("abstract-methods",[Research Design and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Discussion and Implications]))
    if has(s("abstract")) or groups.any(v=>has(s(v.first()))){
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in groups{if has(s(k)){block([#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block(width:100%,below:8pt,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    heading(numbering:none)[Innovation and Translational Significance]
    s("translational-significance")
    if has(s("body")) or ("background-objectives","research-design-methods","results","discussion-implications").any(k=>has(s(k))){pagebreak(weak:true)}
  }
  let main-body()={
    set par(first-line-indent:(amount:.5in,all:true))
    let ordered=(("background-objectives",[Background and Objectives]),("research-design-methods",[Research Design and Methods]),("results",[Results]),("discussion-implications",[Discussion and Implications]))
    let ks=ordered.map(x=>x.first())
    let match-head(h)=if h==none{()}else{
      let v=lower(h.body.at("text",default:""))
      if v in ("results and discussion","results and implications"){("results","discussion-implications")}
      else{
        let aliases=(introduction:"background-objectives",background:"background-objectives","background and objectives":"background-objectives",methods:"research-design-methods","materials and methods":"research-design-methods","research design and methods":"research-design-methods",discussion:"discussion-implications","discussion and implications":"discussion-implications",conclusion:"discussion-implications",conclusions:"discussion-implications")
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
    let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
    let ai-printed=false
    for gr in groups{
      let matched=match-head(gr.head)
      if matched.len()>0{
        let at=calc.min(..matched.map(k=>ks.position(v=>v==k)))
        for (k,label) in ordered.slice(0,at){if k not in represented and k not in emitted and has(s(k)){part(k,label);emitted.push(k);if k=="research-design-methods" and has(s(ai)) and not ai-printed{part(ai,[AI use disclosure],level:2);ai-printed=true}}}
        if at>1 and not ai-printed and has(s(ai)) and "research-design-methods" not in represented and not has(s("research-design-methods")){part(ai,[AI use in research]);ai-printed=true}
      }
      if gr.head!=none{gr.head}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      oni-run-in-headings(gr.items.join(),levels:(4,5))
      if "research-design-methods" in matched and not ai-printed and has(s(ai)){parbreak();part(ai,[AI use disclosure],level:2);ai-printed=true}
      emitted+=matched
      parbreak()
    }
    for (k,label) in ordered{if k not in emitted and has(s(k)){part(k,label);if k=="research-design-methods" and has(s(ai)) and not ai-printed{part(ai,[AI use disclosure],level:2);ai-printed=true}}}
    if has(s(ai)) and not ai-printed{part(ai,[AI use in research])}
    s("tables");s("figures")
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
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<ia-art>])
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<ia-art>])
    show image:i=>pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<ia-art>])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<ia-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("ia-table-note").update(0)
    {
      show footnote:f=>{
        counter("ia-table-note").step()
        context{
          let mark=numbering("a",counter("ia-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<ia-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<ia-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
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
  let deferred(k,legends:false,images-only:false)=context{
    let items=query(<ia-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends and items.any(x=>x.title!=none){pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,x) in items.enumerate(){
      let cap=if x.n!=none or x.title!=none{[#strong[#if k==image{[Figure]}else{x.supplement} #x.n] #linebreak() #if x.title!=none{emph(x.title)}]}
      if not legends and (i>0 or mode=="main"){pagebreak(weak:true)}
      if k==table{
        if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
        table-body(x.body,note:x.note)
      }else if not legends{
        if x.n!=none and not images-only{
          set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
          set figure.caption(position:top)
          show figure.caption:it=>align(left,block(width:100%,{cap;alt-line(x)}))
          oni-figure(x.body,kind:image,caption:x.title)
        }else{align(center,x.body)}
        if not images-only and x.n==none{alt-line(x)}
      }else if cap!=none{block(width:100%,cap)}
      if not images-only{
        if x.translated!=none{x.translated}
        if x.note!=none and k!=table{x.note}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  show footnote.entry:e=>context{if not query(<ia-hidden-note>).any(m=>m.value==e.note.location()) and not query(<ia-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let title-details()=if named{
    heading(numbering:none)[Funding]
    if has(s("funding")){s("funding")}else if g("no_funding",d:false){[No funding was received.]}
    heading(numbering:none)[Conflict of Interest]
    if has(s("competing-interests")){s("competing-interests")}else if g("no_competing_interests",d:false){[None reported.]}
    heading(numbering:none)[Data Availability]
    s("data-availability")
    part("author-contributions",[Author contributions])
    part("ethics-approval",[Ethics approval]);part("consent",[Consent])
    if has(s("acknowledgements")){pagebreak(weak:true);part("acknowledgements",[Acknowledgments])}
  }
  let supplement()={
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    part("appendix",[Appendix])
    part("supplementary",[Supplementary material])
  }
  if mode=="title-page"{title();identity();title-details();return}
  if mode=="cover-letter"{title();if named{identity();s("cover-letter")};return}
  if mode=="graphical-abstract"{set page(width:170mm,height:100mm,margin:0pt,numbering:none);show figure.where(kind:image):f=>f.body;show image:set image(width:170mm,height:100mm,fit:"contain");s("graphical-abstract");return}
  if mode in ("figures","tables"){capture-art({front();main-body()},source-only:true);deferred(if mode=="tables"{table}else{image});return}
  if mode=="supplement"{title();supplement();refs();return}
  title();identity();title-details()
  if has(s("abstract")) or ("abstract-background","abstract-methods","abstract-results","abstract-conclusions").any(k=>has(s(k))){pagebreak(weak:true)}
  if mode=="main"{capture-art({front();main-body()})}else{front();main-body()}
  pagebreak(weak:true)
  refs()
  if mode=="main"{deferred(table);deferred(image)}
  part("figure-legends",[Figure legends])
  if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);heading(numbering:none)[Supplementary Material];supplement()}
  if mode=="complete"{
    if has(s("graphical-abstract")){pagebreak(weak:true);part("graphical-abstract",[Graphical abstract])}
    if named and has(s("cover-letter")){pagebreak(weak:true);part("cover-letter",[Cover letter])}
  }else{
    if has(s("graphical-abstract")){block([The graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}
  }
}