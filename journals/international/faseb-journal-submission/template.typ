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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set table(stroke:none,inset:(x:4pt,y:4pt),align:left+top)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:16pt,weight:"bold",meta.title))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()={
    if authors.len()>0{
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      block(width:100%,below:8pt,[#authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",affiliations.position(x=>x==u)+1)).join(","))}#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", ")#if equal.len()>0{footnote([#equal.map(a=>a.name).join(", ") contributed equally.])}])
      for (i,u) in affiliations.enumerate(){block(width:100%,below:4pt,[#super(numbering("a",i+1)) #u])}
      for a in authors{
        if (("email","orcid","address","phone","present_address","note").any(k=>has(a.at(k,default:"")))){
          block(width:100%,below:3pt,[#a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("orcid",default:"")){[, ORCID: #link(if a.orcid.starts-with("http"){a.orcid}else{"https://orcid.org/"+a.orcid},a.orcid)]}#if has(a.at("note",default:"")){footnote(a.note)}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}])
        }
      }
      if correspondents.len()>0{[*Corresponding author(s):* #correspondents.map(x=>x.name).join(", ")];parbreak()}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let statements()={
    heading(numbering:none)[Data Availability Statement]
    if has(safe("data-availability")){safe("data-availability");parbreak()}
    heading(numbering:none)[Conflict of Interest Statement]
    if has(safe("competing-interests")){safe("competing-interests");parbreak()}else if g("no_competing_interests",d:false){[The authors declare no conflicts of interest.];parbreak()}
    if named{
      heading(numbering:none)[Author Contributions]
      if has(s("author-contributions")){s("author-contributions");parbreak()}
      section("acknowledgements",[Acknowledgments])
      section("funding",[Funding])
      section("consortium-members",[Consortium members])
    }
  }
  let front()={
    section("abstract",[Abstract])
    if has(g("clinical_registration")){block([*Clinical trial registration:* #g("clinical_registration")])}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let main-body()={
    let ordered=(( "introduction",[Introduction]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let keys=ordered.map(x=>x.first())
    let match-head(h)=if h==none{()}else{
      let v=lower(h.body.at("text",default:""))
      if v=="results and discussion"{("results","discussion")}
      else{
        let aliases=(introduction:"introduction",methods:"methods","materials and methods":"methods","materials & methods":"methods",discussion:"discussion",conclusion:"conclusions",conclusions:"conclusions")
        let k=aliases.at(v,default:v)
        if k in keys{(k,)}else{()}
      }
    }
    let body=s("body")
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let groups=()
    let group=(head:none,items:(),key:none,matched:())
    for e in nodes{
      if e.func()==heading and e.depth==1{
        if group.head!=none or group.items.len()>0{groups.push(group)}
        let matched=match-head(e)
        group=(head:e,items:(),key:if matched.len()>0{matched.first()}else{group.key},matched:matched)
      }else{group.items.push(e)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let ethical()={if has(safe("ethics")){section(if named{"ethics"}else{"ethics-blind"},[Ethical approval]);parbreak()};if has(safe("ai-declaration")){section(if named{"ai-declaration"}else{"ai-declaration-blind"},[Use of generative AI]);parbreak()}}
    let has-ethics=has(safe("ethics")) or has(safe("ai-declaration"))
    let emitted=()
    for gr in groups.filter(gr=>gr.key==none){if gr.head!=none{gr.head};gr.items.join();parbreak()}
    for (k,label) in ordered{
      let gs=groups.filter(gr=>gr.key==k)
      if gs.len()>0{
        for gr in gs{
          if gr.head!=none{gr.head}
          if k=="methods" and "methods" in gr.matched and k not in emitted{ethical()}
          for key in gr.matched{if key not in emitted and has(s(key)){s(key);parbreak()};emitted.push(key)}
          gr.items.join()
          parbreak()
        }
      }else if k not in emitted and (has(s(k)) or (k=="methods" and has-ethics)){heading(numbering:none,label);if k=="methods"{ethical()};if has(s(k)){s(k)};emitted.push(k)}
    }
  }
  let contents()={front();main-body();s("tables");s("figures")}
  let capture-art(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<faseb-art>])
      if not source-only{notice(if f.kind==image and mode=="revision"{[#f.supplement #n is supplied separately; caption at the end.]}else{[#f.supplement #n is shown at the end.]})}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<faseb-art>#if not source-only{notice([Table is shown at the end.])}])
    show image:i=>{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<faseb-art>]);if not source-only{notice(if mode=="revision"{[Figure is supplied separately.]}else{[Figure is shown at the end.]})}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<faseb-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("faseb-table-note").update(0)
    {
      show footnote:f=>{
        counter("faseb-table-note").step()
        context{
          let mark=("†","‡","§","¶").at(calc.rem(counter("faseb-table-note").get().first() - 1,4))* (calc.floor((counter("faseb-table-note").get().first() - 1)/4)+1)
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<faseb-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:4pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<faseb-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false,show-caption:true)=context{
    let items=query(<faseb-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none)[Figure legends]}
      for x in items{if x.title!=none{block(width:100%,below:8.7pt,[*#x.supplement #x.n.* #x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode in ("main","revision"){pagebreak(weak:true)}
        let cap=if x.title!=none{[#x.supplement #x.n. #x.title]}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if x.n!=none and x.title!=none and show-caption{
            set figure(supplement:x.supplement,numbering:_=>x.n,alt:x.alt)
            oni-figure(x.body,kind:image,caption:x.title)
          }else{if x.n!=none{block([#x.supplement #x.n])};align(center,x.body)}
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{
    if not query(<faseb-inline-note>).any(m=>m.value==f.note.location()) and not query(<faseb-table-note>).any(m=>m.value.loc==f.note.location()){f}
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
        show figure.where(kind:image).or(figure.where(kind:table)):set figure(numbering:n=>numbering("A1",letter,n))
        set math.equation(numbering:n=>[(#numbering("A1",letter,n))])
        e
      }
    }
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    section("supporting-information",[Supporting information])
    section("supplementary",[Supplementary material])
  }
  let ga()={
    title()
    if named and authors.len()>0{block(authors.map(a=>[#a.name#if correspondents.any(x=>x.name==a.name){super("*")}]).join(", "))}
    if has(s("graphical-abstract")){
      show figure.where(kind:image):f=>f.body
      show image:set image(width:50mm,height:60mm,fit:"contain")
      align(center,s("graphical-abstract"))
    }
    if has(s("graphical-summary")){s("graphical-summary")}
  }
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none);show footnote.entry:none
    capture-art(contents(),source-only:true)
    deferred(if mode=="tables"{table}else{image},legends:mode=="captions")
    if mode=="captions"{section("figure-legends",[Additional figure legends])}
    return
  }
  if mode=="appendix"{title();appendix();return}
  if mode=="supplement"{title();supplement();return}
  if mode=="graphical-abstract"{ga();return}
  if mode=="cover-letter"{title();if named{title-details();if has(g("article_type")){block([*Manuscript type:* #g("article_type")])};s("cover-letter")};return}
  title()
  if named{title-details();if has(s("preprint-note")){section("preprint-note",[Preprint disclosure])}}
  if has(g("article_type")){block(g("article_type"))}
  if mode=="revision"{pagebreak(weak:true)}
  if mode=="preview"{contents()}else{
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<faseb-inline-note>]);h(.25em);[(#f.body)]}
    capture-art(contents())
  }
  statements()
  refs()
  if mode!="preview"{
    deferred(table)
    deferred(image,legends:true)
    section("figure-legends",[Additional figure legends])
    if mode=="main"{context{if query(<faseb-art>).any(m=>m.value.kind==image){pagebreak(weak:true)}};deferred(image,show-caption:false)}
  }else{section("figure-legends",[Additional figure legends])}
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if mode=="preview"{
    if has(s("appendix")){pagebreak(weak:true);appendix()}
    if has-si{pagebreak(weak:true);supplement()}
    if has(s("graphical-abstract")) or has(s("graphical-summary")){pagebreak(weak:true);ga()}
    if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}
  }else{
    if has(s("appendix")){notice([The appendix is supplied separately.])}
    if has-si{notice([Supplementary information is supplied separately.])}
    if has(s("graphical-abstract")) or has(s("graphical-summary")){notice([The graphical abstract is supplied separately.])}
    if named and has(s("cover-letter")){notice([The cover letter is supplied separately.])}
  }
}
