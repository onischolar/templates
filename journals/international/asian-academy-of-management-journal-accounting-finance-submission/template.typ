#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("export_mode",d:"main")
  let main=mode=="main"
  let separate=mode in ("figures-file","tables-file","legends-file")
  let lead=15.6pt
  let aff(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  let fin(k)=if named{s(k)}else{s(k+"-blind")}
  let new()=pagebreak(weak:true)
  let para=12pt+lead
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures
  set page(paper:"a4",margin:25mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en",region:"GB",hyphenate:false)
  set par(first-line-indent:0pt,leading:lead,spacing:para,justify:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(width:100%,sticky:true,above:para,below:lead)
  show heading.where(level:1):h=>block(width:100%,sticky:true,above:24pt,below:14pt,align(left,upper(h.body)))
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(weight:"bold")
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)):set text(weight:"bold",style:"italic")
  show quote.where(block:true):q=>block(width:100%,inset:(left:36pt,right:36.85pt),above:para,below:para,{
    set text(size:11pt)
    set par(first-line-indent:0pt,leading:1.65pt,spacing:12.65pt,justify:true)
    q.body
    if q.attribution!=none{parbreak();align(right,[— #q.attribution])}
  })
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
  show figure.caption:set block(width:100%,sticky:true,below:3pt)
  show figure.caption.where(kind:table):c=>context block(width:100%,sticky:true,{
    align(left,[#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}])
    linebreak()
    align(left,emph(c.body))
  })
  show figure.caption.where(kind:image):c=>context block(width:100%,align(center,[#emph[#c.supplement #if c.numbering!=none{c.counter.display(c.numbering)}.] #c.body]))
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true):set block(above:24pt,below:24pt)
  let art-num(f)=numbering(f.numbering,counter(figure.where(kind:f.kind)).at(f.location()).first())
  let dest(k,n)=label("collected-"+(if k==table{"table"}else{"figure"})+"-"+str(n))
  let capture(f,notice:false)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=art-num(f)
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<aam-art>])
    if notice{block(width:100%,above:6pt,below:6pt,align(center,emph[Insert #f.supplement #n here]))}
  }
  let capture-raw(t)=pdf.artifact([#metadata((kind:table,n:none,body:t))<aam-art>])
  let source(content,k)={
    set footnote.entry(separator:none)
    set figure(alt:"Artwork supplied separately.")
    show figure:f=>if f.kind==k{capture(f)}
    show table:t=>if k==table{capture-raw(t)}
    show selector(text).or(raw).or(quote).or(heading).or(ref).or(math.equation):none
    show selector(list).or(enum).or(parbreak):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<aam-source-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context{if not query(<aam-source-note>).any(m=>m.value==f.note.location()){f}}
  let app=heading.where(level:1,supplement:[Appendix])
  show ref:r=>context{
    let x=r.element
    if x!=none and x.func()==figure and x.kind in (image,table){
      let matches=query(<aam-art>).filter(m=>m.value.at("origin",default:none)==x.location())
      if matches.len()>0{
        let n=matches.first().value.n
        let name=if r.supplement==auto{x.supplement}else{r.supplement}
        link(dest(x.kind,n),[#if name!=none{[#name ]}#n])
      }else{r}
    }else if x!=none and x.func()==heading and x.level==1 and x.supplement==[Appendix] and query(app).len()==1{link(r.target,[Appendix])}
    else{r}
  }
  let collected(k,images:true)=context{
    let items=query(<aam-art>).map(m=>m.value).filter(m=>m.kind==k)
    if k==image and has(s("figure-legends")) and not images{heading(numbering:none)[Figure legends];s("figure-legends");parbreak()}
    for (i,x) in items.enumerate(){
      if main or (i>0 and (k==table or images)){new()}
      if x.n==none{x.body;continue}
      pdf.artifact([#metadata(none)#dest(k,x.n)])
      set text(size:10pt)
      set par(first-line-indent:0pt,leading:1.5pt,spacing:1.5pt)
      if k==table{
        block(width:100%,sticky:true,below:6pt,[#x.supplement #x.n \ #emph(x.title)])
        x.body
      }else{
        if images{align(center,x.body)}
        block(width:100%,above:6pt,align(center,[#emph[#x.supplement #x.n.] #x.title]))
      }
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(text(size:9pt,x.note))}
      x.footnotes
    }
  }
  let single=1.8pt
  let titlecase=text(size:14pt,weight:"bold",upper(meta.title))
  let title-page(details:true)={
    block(width:100%,below:13.8pt,sticky:true,{set par(first-line-indent:0pt,justify:false,leading:18.2pt,spacing:18.2pt);align(left,titlecase)})
    if details and named{
      align(center,{
        set par(first-line-indent:0pt,leading:single,spacing:single,justify:false)
        strong(authors.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(x=>x==u)+1)).join(","))}#if a in contacts{super[\*]}]).join([, ],last:[ and ]))
        for (i,u) in units.enumerate(){parbreak();[#super(str(i+1))#u]}
        v(7pt)
        let primary=if contacts.len()>0{contacts}else{authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
        for a in primary{
          parbreak()
          [\*Corresponding author: #a.name#if has(a.at("email",default:"")){[, #link("mailto:"+a.email,a.email)]}]
        }
        if has(g("correspondence_address")){parbreak();g("correspondence_address")}
        if has(s("correspondence")){parbreak();s("correspondence")}
        if has(g("present_address")){footnote([Present address: #g("present_address")])}
        if has(s("author-note")){parbreak();s("author-note")}
      })
    }
  }
  let section(t,c)=if has(c){heading(numbering:none,t);c;parbreak()}
  let manuscript-abstract()={
    if has(s("abstract")){
      block(width:100%,sticky:true,strong[ABSTRACT])
      block(width:100%,{
        set text(size:12pt,style:"italic")
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        s("abstract")
      })
    }
    if meta.keywords_list.len()>0{block(width:100%,above:9pt,below:para,[#strong[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let funding()=if named{
    let status=g("funding_status")
    let agency=g("funding_agency")
    let grant=g("grant_number")
    if has(s("funding")) or has(agency) or has(grant) or status=="no-grant"{
      if has(s("funding")){s("funding");parbreak()}
      if has(agency){[This work was supported by #agency#if has(grant){[ \[grant number #grant\]]}.]}
      else if has(grant){[Grant number: #grant.]}
      else if status=="no-grant"{[This research received no specific grant from any funding agency in the public, commercial, or not-for-profit sectors.]}
    }
  }
  let endmatter()={
    section([Ethics statement],fin("ethics-statement"))
    section([Consent],fin("consent"))
    section([Data availability],fin("data-availability"))
    section([Competing interests],fin("competing-interests"))
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(g("funding_agency")) or has(g("grant_number")) or g("funding_status")=="no-grant"){heading(numbering:none)[Acknowledgements];s("acknowledgements");parbreak();funding()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}else{s("bib_manual")}
  }
  let appendices()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    set figure(numbering:n=>numbering("A1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A1",calc.max(1,counter(heading).get().first()),n))])
    show heading.where(level:1):h=>{
      for c in (counter(figure.where(kind:image)),counter(figure.where(kind:table)),counter(math.equation)){c.update(0)}
      if not separate{block(width:100%,sticky:true,above:para,below:lead,context strong([APPENDIX #if query(app).len()>1{counter(heading).display("A")} #h.body]))}
    }
    s("appendix")
  }
  if mode=="title-page"{title-page()}
  else if separate{
    let k=if mode=="tables-file"{table}else{image}
    source({s("body");s("tables");s("figures");appendices()},k)
    let explicit=if k==table{s("tables")}else{s("figures")}
    if has(explicit){
      show figure:f=>pdf.artifact([])
      show table:t=>pdf.artifact([])
      explicit
    }
    collected(k,images:mode!="legends-file")
  }else{
    title-page(details:named)
    manuscript-abstract()
    {
      show figure.where(kind:image):f=>if main{capture(f,notice:true)}else{f}
      show figure.where(kind:table):f=>if main{capture(f,notice:true)}else{f}
      show table:t=>if main{capture-raw(t)}else{t}
      s("body")
      endmatter()
      refs()
      s("tables")
      s("figures")
      appendices()
    }
    if has(s("figure-legends")){section([Figure legends],s("figure-legends"))}
    if main{collected(table);collected(image)}
  }
}
