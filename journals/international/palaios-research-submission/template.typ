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
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",hyphenate:false,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document") if g("line_numbers",d:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"regular")
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:1):h=>block(width:100%,sticky:true,align(center,upper(h.body)))
  show heading.where(level:2):h=>block(width:100%,sticky:true,align(center,h.body))
  show heading.where(level:3):it=>[#h(.5in)#emph[#it.body.]—]
  show heading.where(level:4):set text(weight:"regular",size:11pt)
  show heading.where(level:5):set text(weight:"regular",style:"italic",size:11pt)
  show list:it=>enum(..it.children.map(x=>x.body))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:none,inset:(x:4pt,y:7.8pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let section(k,title)=if has(s(k)){
    let c=s(k)
    let nd=c.at("children",default:(c,))
    if not nd.any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(numbering:none,title)}
    c
  }
  let title()=if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(upper(meta.title))))}
  let notice(t)=block(width:100%,above:6pt,below:6pt,text(size:10pt,style:"italic",t))
  let title-details()=if named{
    if authors.len()>0{
      block(width:100%,align(center,authors.map(a=>[#upper(a.name)#if units(a).len()>0{super(units(a).map(u=>str(affiliations.position(x=>x==u)+1)).join(","))}]).join([, ])))
      for (i,u) in affiliations.enumerate(){block(width:100%,align(center,emph([#super(str(i+1)) #u])))}
      for a in authors{
        if has(a.at("address",default:"")){block(width:100%,align(center,emph([#a.name: #a.address])))}
        if has(a.at("present_address",default:"")){block(width:100%,align(center,emph([#a.name — Present address: #a.present_address])))}
      }
      if has(s("author-note")){s("author-note");parbreak()}
      for a in correspondents{if has(a.at("email",default:"")){block(width:100%,align(center,[email: #link("mailto:"+a.email,a.email)]))}}
      if has(g("running_title")){block(emph([RRH: #upper(g("running_title"))]))}
      let lrh=g("left_running_head")
      if not has(lrh){
        let short-name(a)={
          let tokens=a.name.split(" ").filter(x=>x!="")
          if tokens.len() < 2{a.name}else{tokens.slice(0,-1).map(x=>x.at(0)+".").join()+" "+tokens.last()}
        }
        lrh=if authors.len()>2{short-name(authors.first())+" ET AL."}else{authors.map(short-name).join(" AND ")}
      }
      if has(lrh){block(emph([LRH: #upper(lrh)]))}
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
    if named{section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("author-contributions",[Author contributions]);section("ai-declaration",[AI disclosure])}
    if has(safe("competing-interests")){statement("competing-interests",[Conflict of interest])}
    else if g("no_competing_interests",d:false){heading(numbering:none)[Conflict of interest];[The authors declare no conflict of interest.];parbreak()}
    statement("data-availability",[Data availability])
  }
  let front()={
    if has(s("abstract")){block(width:100%,strong([ABSTRACT: #s("abstract")]))}
    if meta.keywords_list.len()>0{block(width:100%,[Keywords: #meta.keywords_list.join(", ")])}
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
    let body=oni-run-in-headings(s("body"),levels:(3,))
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
    let ethical()={if has(safe("ethics")){heading(level:2,numbering:none)[Ethics];safe("ethics");parbreak()};if has(safe("ai-methods")){heading(level:2,numbering:none)[Use of artificial intelligence];safe("ai-methods");parbreak()}}
    let extra=has(safe("ethics")) or has(safe("ai-methods"))
    let available(k)=has(s(k)) or (k=="methods" and extra)
    let emit(k,label)={
      if k=="methods"{heading(numbering:none,label);ethical();if has(s(k)){s(k)}}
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
      if meth and not gr.items.any(ethics-head){ethical()}
      for k in matched{if k not in emitted and has(s(k)){s(k);parbreak()}}
      for e in gr.items{e;if meth and ethics-head(e) and has(safe("ethics")){safe("ethics");parbreak()}}
      emitted+=matched
      parbreak()
    }
    for (k,label) in ordered{if k not in emitted and available(k){emit(k,label)}}
  }
  let contents()={front();main-body();s("tables");s("figures");section("appendix",[Appendix])}
  let marker(t)=notice(if mode in ("main","preview"){[#t appears after the captions.]}else{[#t is supplied separately.]})
  let capture-art(content,source-only:false,inline:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes},alt:f.at("alt",default:none)))<palaios-art>])
      if inline{f}else if not source-only{marker([#f.supplement #n])}
    }
    show table:t=>if inline{t}else{pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:none,alt:none))<palaios-art>#if not source-only{marker([Table])}])}
    show image:i=>if inline{i}else{pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:none,alt:i.at("alt",default:none)))<palaios-art>]);if not source-only{marker([Figure])}}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<palaios-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body,note:none)=context{
    let start=here()
    counter("palaios-table-note").update(0)
    {
      show footnote:f=>{
        counter("palaios-table-note").step()
        context{
          let mark=numbering("a",counter("palaios-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<palaios-table-note>]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:15.6pt,[#emph[Note.] #note])}
    context{
      for m in query(selector(<palaios-table-note>).after(start).before(here())){
        block(width:100%,above:15.6pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  let deferred(k,legends:false)=context{
    let items=query(<palaios-art>).map(m=>m.value).filter(x=>x.kind==k)
    if legends{
      if items.any(x=>x.title!=none){heading(numbering:none,if k==image{[Figure captions]}else{[Table captions]})}
      for x in items{if x.title!=none{block(width:100%,below:8pt,[#strong(smallcaps([#if k==image{[Fig.]}else{[Table]} #x.n.]))—#x.title]);if x.note!=none{x.note};if x.translated!=none{x.translated}}}
    }else{
      for (i,x) in items.enumerate(){
        if i>0 or mode in ("main","preview"){pagebreak(weak:true)}
        let cap=if x.n!=none{strong(smallcaps([#if k==image{[Fig.]}else{[Table]} #x.n.]))}
        if k==table{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          table-body(x.body,note:x.note)
        }else{
          if cap!=none{block(width:100%,sticky:true,below:5pt,cap)}
          align(center,x.body)
        }
        if x.note!=none and k!=table{x.note}
        if x.translated!=none{x.translated}
        if x.footnotes!=none{x.footnotes}
      }
    }
  }
  set footnote.entry(separator:none)
  show footnote.entry:f=>context{
    if not query(<palaios-inline-note>).any(m=>m.value==f.note.location()) and not query(<palaios-table-note>).any(m=>m.value.loc==f.note.location()){f}
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    section("supporting-information",[Supporting Online Material])
    section("supplementary",[Supplementary material])
  }
  if mode in ("figures","tables","captions"){set footnote.entry(separator:none);show footnote.entry:none;capture-art(contents(),source-only:true)
    if mode=="captions"{deferred(image,legends:true);section("figure-legends",[Additional figure captions]);deferred(table,legends:true)}
    else{deferred(if mode=="tables"{table}else{image})};return
  }
  if mode=="supplement"{supplement();return}
  if mode=="cover-letter"{if named{title();title-details();section("cover-letter",[Cover letter]);if g("no_competing_interests",d:false){[The authors declare no conflict of interest.]}};return}
  title()
  if named{title-details()}
  if mode=="title-page"{return}
  capture-art(contents())
  statements()
  refs()
  deferred(image,legends:true)
  section("figure-legends",[Additional figure captions])
  deferred(table,legends:true)
  let has-si=has(s("supporting-information")) or has(s("supplementary"))
  if has-si and mode!="preview"{notice([Supplementary material is supplied separately.])}
  if mode in ("main","preview"){deferred(image);deferred(table)}
  if mode=="preview"{if has-si{pagebreak(weak:true);supplement()};if named and has(s("cover-letter")){pagebreak(weak:true);section("cover-letter",[Cover letter])}}
}
