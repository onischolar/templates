#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_mode",d:"main")
  let complete=mode=="complete"
  let article=g("article_type",d:"original")
  let metabolism=g("journal_profile",d:"life-medicine")=="life-metabolism"
  let original=article in ("original","resource") or (metabolism and article in ("short","method","clinical-study"))
  let brief=article in ("letter","preview","highlight","news") or (metabolism and article in ("technical-note","commentary","editorial"))
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:if named and mode in ("main","revision","complete","cover-letter"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:13pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  set table(align:left+top,inset:4pt,stroke:(_,y)=>if y==0{(top:0.75pt,bottom:0.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
  set figure(numbering:"1",gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set block(width:100%)
  set figure.caption(separator:[. ])
  set math.equation(numbering:"(1)")
  let notes-of(c)=if c==none{()}else if c.func()==footnote{(c.body,)}else{c.at("children",default:()).map(notes-of).flatten()+notes-of(c.at("body",default:none))}
  show footnote.entry:e=>context if not query(<lifemed-note-source>).any(m=>m.value==e.note.location()) and not query(<lifemed-art-note>).any(m=>m.value==e.note.location()) {e}
  let image-alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt-values).flatten()+image-alt-values(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alt-values(body).filter(a=>a not in (none,"") and a!=number-text(title)).dedup()
  let alt-line(values)=block(width:100%,above:4pt,align(left,[*Alt text:* #if values.len()==0{[Please add a description of this figure for readers who cannot see it.]}else{values.join("; ")}]))
  let note-symbol(n)=numbering("a",n)
  let table-with-notes(body,note,caption)={
    let notes=notes-of(body)
    caption
    {
      counter("lifemed-note").update(0)
      show footnote:f=>{
        counter("lifemed-note").step()
        context{[#super(note-symbol(counter("lifemed-note").get().first()))#metadata(f.location())<lifemed-note-source>]}
      }
      body
    }
    if note!=none{block(above:5pt,note)}
    for (i,n) in notes.enumerate(){block(width:100%,[#super(note-symbol(i+1)) #n])}
  }
  show:oni-figures.with(layout:p=>if p.kind==table{p.words;table-with-notes(p.body,p.note,p.captions);p.footnotes}else{oni-figure-layout(p)})
  let field(l,v,level:1,required:false)=if has(v) or required{heading(numbering:none,level:level,l);if has(v){v;parbreak()}}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let major(l)=heading(numbering:none,text(size:13pt,l))
  let title()=if has(meta.title){align(center,block(width:100%,sticky:true,below:6pt,text(size:16pt,weight:"bold",meta.title)))}
  let correspondence()=if named{
    for a in authors.filter(x=>x.at("corresponding",default:false)){pair([Correspondence],[#a.name#if has(a.at("email",default:"")){[, #a.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}])}

  }
  let identity()={
    title()
    if named{
      align(center,authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")} #if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){if has(a.at("present_address",default:"")){super(",")};footnote(a.note)}]).join([, ]));parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{if has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])};pair([ORCID],a.at("orcid",default:""))}
      correspondence()
    }
  }
  let title-page()={identity();if metabolism{pair([Running head],g("running_head"))}}
  let abstract()={
    if brief{
      if has(s("stand-first")){s("stand-first");parbreak()}
      if has(s("abstract")){if complete{field([Abstract],s("abstract"))}else{block[An abstract is not included in this article type.]}}
    }else{
      field([Abstract],s("abstract"))
      if has(s("stand-first")){s("stand-first");parbreak()}
    }
    if meta.keywords_list.len()>0{
      if (brief or article=="forum") and not complete{block[Keywords are not included in this article type.]}else{pair([Keywords],meta.keywords_list.join("; "))}
    }
    field([List of abbreviations],s("abbreviations"))
  }
  let statements()={
    if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],(s("author-contributions"),s("credit")).filter(has).join([ ]))}
    field([Funding],priv("funding"))
    field([Conflict of interest],if has(priv("competing-interests")){priv("competing-interests")}else if not named{[Withheld for anonymous review.]}else{none},required:true)
    field([Data availability],priv("data-availability"))
    field([Declaration of AI use],priv("ai-declaration"))
  }
  let methods-statements()={pair([Research ethics],priv("ethics"));pair([Informed consent],priv("consent"));field([Reporting guidelines],s("reporting-note"),level:2)}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    major([References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}else{s("bib_manual")}
  }
  let art-record(f)=context{
    let p=oni-parts(f)
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
    pdf.artifact([#metadata((kind:f.kind,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))},supplement:f.supplement,body:data.body,title:data.title,translated:data.translated,note:data.note,footnotes:data.footnotes,alt:meaningful-alt(data.body,data.title)))<lifemed-art>])
  }
  let raw-record(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none,alt:()))<lifemed-art>])
  let draw(item,legends:false)={
    let cap=if item.n!=none{block(width:100%,above:6pt,below:5pt,sticky:item.kind==table,[*#item.supplement #item.n.* #if item.title!=none{item.title}])}else{item.title}
    if item.kind==table{
      table-with-notes(item.body,item.note,cap)
      if item.translated!=none{item.translated}
    }else{
      if legends{
        cap
        if item.translated!=none{block(width:100%,item.translated)}
        alt-line(item.alt)
        if item.note!=none{block(width:100%,item.note)}
      }else{align(center,item.body);cap;if item.translated!=none{block(width:100%,item.translated)};alt-line(item.alt);if item.note!=none{block(width:100%,item.note)}}
    }
    item.footnotes
  }
  let appendices()=context{
    let doc=s("appendix")
    if not has(doc){return}
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let a=ns.pos();if a.len()==1{[Appendix #numbering("A",..a)]}else{numbering("A.1",..a)}},supplement:[])
    let parts=doc.at("children",default:(doc,))
    let arm=0
    if not parts.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for el in parts{
      if el.func()==heading and el.depth==1{
        arm+=1
        for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
        el
      }else{
        let n=calc.max(arm,1)
        show figure.where(kind:image):set figure(supplement:[Fig.],numbering:i=>numbering("A.1",n,i))
        show figure.where(kind:table):set figure(supplement:[Table],numbering:i=>numbering("A.1",n,i))
        set math.equation(numbering:i=>[(#numbering("A.1",n,i))])
        el
      }
    }
  }

  let ordered=(( "introduction",[Introduction]),("results",[Results]),("discussion",[Discussion]),("research-limitations",if metabolism{[Limitations of the study]}else{[Research limitations]}),("methods",if metabolism{[Materials and Methods]}else{[Materials and methods]}))
  let keys=ordered.map(x=>x.first())
  let match-head(h)={
    if h==none{return ()}
    let l=lower(number-text(h.body))
    if l in ("results and discussion","results & discussion","results/discussion"){return ("results","discussion")}
    let alias=(introduction:"introduction",background:"introduction",results:"results",discussion:"discussion",conclusion:"discussion",conclusions:"discussion","research limitations":"research-limitations",limitations:"research-limitations","study limitations":"research-limitations","limitations of the study":"research-limitations",methods:"methods","materials and methods":"methods","experimental procedures":"methods","materials & methods":"methods")
    let k=alias.at(l,default:none);if k==none{()}else{(k,)}
  }
  let filled(k)=has(s(k)) or (k=="methods" and ("ethics","consent").any(x=>has(priv(x))))
  let slot(k)={if has(s(k)){s(k);parbreak()};if k=="methods"{methods-statements()}}
  let body-content()={
    let doc=s("body");let groups=();let group=(head:none,items:())
    for n in if has(doc){doc.at("children",default:(doc,))}else{()}{
      if n.func()==heading and n.depth==1{if group.head!=none or group.items.len()>0{groups.push(group)};group=(head:n,items:())}
      else{group.items.push(n)}
    }
    if group.head!=none or group.items.len()>0{groups.push(group)}
    let represented=groups.map(g=>match-head(g.head)).flatten()
    let emitted=()
    // Keep unknown headings with their preceding author section; reorder only recognized article groups.
    if original{
      let anchor=none
      let anchored=()
      for g in groups{
        let matched=match-head(g.head)
        if matched.len()>0{anchor=matched.first()}
        anchored.push((anchor:anchor,g:g))
      }
      for entry in anchored.filter(e=>e.anchor==none){if entry.g.head!=none{entry.g.head};entry.g.items.join()}
      for (k,l) in ordered{
        let gs=anchored.filter(e=>e.anchor==k).map(e=>e.g)
        if gs.len()>0{
          for g in gs{
            let matched=match-head(g.head)
            if g.head!=none{g.head}
            for m in matched{if m not in emitted{slot(m);emitted.push(m)}}
            g.items.join();parbreak()
          }
        }else if k not in emitted and filled(k){heading(numbering:none,l);slot(k);emitted.push(k)}
      }
    }else{
      for g in groups{
        let matched=match-head(g.head)
        if original and matched.len()>0{
          let at=calc.min(..matched.map(k=>keys.position(x=>x==k)))
          for (k,l) in ordered.slice(0,at){if k not in represented and k not in emitted and filled(k){heading(numbering:none,l);slot(k);emitted.push(k)}}
        }
        if g.head!=none{g.head}
        for k in matched{if k not in emitted{slot(k);emitted.push(k)}}
        g.items.join();parbreak()
      }
      for (k,l) in ordered{if k not in emitted and filled(k){heading(numbering:none,l);slot(k);emitted.push(k)}}
    }
    s("figures");s("tables")
  }
  let capture-only()={
    show:oni-figures
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote):_=>[]
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<lifemed-art-note>])}
    show figure.where(kind:image).or(figure.where(kind:table)):art-record
    show table:raw-record
    body-content()
  }
  let revision-body()={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      art-record(f)
      if f.numbering!=none{block(above:6pt,below:6pt,[#f.supplement #numbering(f.numbering,..f.counter.at(f.location())) #if f.kind==image and not complete{[is supplied separately; its legend follows the references.]}else{[appears after the references.]}])}
    }
    show table:t=>pdf.artifact([#raw-record(t)#block(above:6pt)[Unnumbered table appears after the references.]])
    body-content()
  }
  let replay(kind,legends:false)=context for (i,item) in query(<lifemed-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){if i>0 and not legends{pagebreak(weak:true)};draw(item,legends:legends)}
  let supp()={
    for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table))){c.update(0)}
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    appendices();field([Supporting information],s("supplementary"));field([Supplementary references],s("supplementary-references"))
  }
  let source-figures()=context for (i,item) in query(<lifemed-art>).map(m=>m.value).filter(x=>x.kind==image).enumerate(){if i>0{pagebreak(weak:true)};align(center,item.body);if item.n!=none{block(width:100%,[#item.supplement #item.n])}}
  if mode=="title-page"{title-page()}
  else if mode=="supplement"{title();supp();refs()}
  else if mode=="figures"{capture-only();source-figures()}
  else if mode=="captions"{capture-only();replay(image,legends:true);field([Additional figure legends],s("figure-legends"))}
  else if mode=="tables"{capture-only();replay(table)}
  else if mode=="cover-letter"{title();if named{field([Cover letter],s("cover-letter"))}}
  else{
    title-page();pagebreak(weak:true);abstract();revision-body();statements();refs()
    if not metabolism{
    context if query(<lifemed-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    }
    context if query(<lifemed-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);major([Figure legends]);replay(image,legends:true);s("figure-legends")}
    if metabolism{
    context if query(<lifemed-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    }
    if complete{context if query(<lifemed-art>).any(m=>m.value.kind==image){pagebreak(weak:true);source-figures()};supp();if named{field([Cover letter],s("cover-letter"))}}
    else{
      if ("appendix","supplementary","supplementary-references").any(k=>has(s(k))){block[Supplementary material is supplied separately.]}
      if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
    }
  }
}
