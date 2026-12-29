#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  // Preserve a manuscript heading label when applying the required heading layout.
  let labelled-heading(old, replacement) = {
    let tag = old.at("label", default: none)
    if tag == none { replacement } else { [#replacement#tag] }
  }

  let named=not meta.is_blind
  let aa=if named {meta.authors} else {()}
  let cm=latin-serif.slice(4)
  let fs=12pt
  let small=10.9pt
  let lead=11.32pt
  let width=466pt; let nd=7pt
  let indent=15pt; let side=72pt
  let split-addr(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let addrs=aa.map(split-addr).flatten().dedup()
  let symbols=("*","†","‡","§","¶","‖")
  let bynote(a)=a.at("email",default:"")!="" or a.at("present_address",default:"")!="" or a.at("homepage",default:"")!="" or a.at("author_note",default:"")!=""
  let notes=aa.enumerate().filter(((i,a))=>bynote(a)).map(((i,a))=>i)
  let mark(i)=symbols.at(calc.rem(i,symbols.len()))*(1+calc.floor(i / symbols.len()))
  let org=if named {meta.at("collaboration",default:"")} else {""}
  let supaddr=meta.at("superscript_address",default:false) or aa.len()>5 or org!=""
  let date=meta.at("date",default:"")
  let stamp=if named {meta.at("preprint_number",default:"")} else {""}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(paper:"us-letter",columns:1,
    margin:(left:side,right:612pt - side - width,top:72pt,bottom:57pt),
    header-ascent:28pt,
    header:context {
      set text(font:cm,size:small)
      set par(first-line-indent:0pt)
      if counter(page).get().first()==1 and stamp!="" {align(right,stamp)}
    },
    footer-descent:26pt,
    footer:context {
      set text(font:cm,size:fs)
      set par(first-line-indent:0pt)
      align(center,counter(page).display("1"))
    })
  set text(font:cm,size:fs,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:indent,all:true),leading:lead,spacing:lead,justify:true)
  show regex("\\S{38,}"): it=>it.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  show heading: set text(size:small,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(sticky:true,above:18pt,below:18pt)
  show heading: it=>context {
    let nums=counter(heading).at(it.location())
    let pref=if it.numbering==none {[]} else {[#numbering(it.numbering,..nums) #h(.6em)]}
    let title=if it.depth==1 and it.supplement!=[Appendix] {upper(it.body)} else {it.body}
    let content=if it.depth>=3 {emph([#pref#title])} else {[#pref#title]}
    align(left,
      block(inset:(left:if it.depth>=2 {indent} else {0pt}),content))
  }
  set heading(numbering:(..idx)=>{
    let a=idx.pos(); numbering(("I.","A.","1.","a.").at(calc.min(a.len(),4)-1),a.last()) })
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let v=it.element
    if v!=none and v.func()==math.equation {link(v.location(),numbering(v.numbering,..counter(math.equation).at(v.location())))}
    else {it}
  }
  set footnote(numbering:"1")
  let nfoot(loc)=context str(counter(footnote).at(loc).first() - query(selector(<aps-tab-note>).before(loc)).len())
  show footnote: f=>context {
    let l=f.location(); let e=query(<aps-page-note>).find(x=>x.value==l)
    if f.numbering=="1" {if e==none {super(nfoot(l))} else {link(e.location(),super(nfoot(l)))}}
  }
  show footnote.entry: f=>context {
    let l=f.note.location()
    if not query(<aps-tab-note>).any(t=>t.value.loc==l) {
      set text(size:nd); set par(leading:3pt,first-line-indent:0pt,spacing:4pt)
      let sign=if f.note.numbering=="1" {nfoot(l)} else {numbering(f.note.numbering,1)}
      [#metadata(l) <aps-page-note>#link(l,super(sign))#h(.32em)#f.note.body]
    }
  }
  set footnote.entry(clearance:8pt,gap:3pt,separator:line(length:1in,stroke:.4pt))
  show figure.where(kind:image): set figure(supplement:[FIG.])
  show figure.where(kind:table): set figure(supplement:[TABLE],numbering:"I")
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(size:small)
  show figure.caption: set par(leading:9pt,first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let cap=if it.numbering==none {it.body} else {[#it.supplement #it.counter.display(it.numbering). #it.body]}
    block(width:100%,sticky:it.position==top,layout(area=>align(if measure(cap).width<=area.width {center} else {left},cap)))
  }
  set table(inset:(x:3pt,y:4pt),stroke:(_,y)=>(bottom:if y==0 {.4pt}))
  show table: set text(size:small)
  show table: set par(leading:10pt,first-line-indent:0pt,justify:false)
  let table-layout(it,f)=if it.children.any(x=>x.func()==table.footer){it}else{context {
    let owner=here()
    let floating=f.scope=="parent" and f.placement!=none
    let initial=counter(footnote).at(owner).first()
    let c=counter("aps-table-note")
    let rule()=line(length:100%,stroke:.4pt)
    block(width:100%,breakable:true,{
      set footnote(numbering:if floating {n=>numbering("a",calc.max(1,n - initial))} else {"1"})
      show footnote: f=>context {c.step();context {
        let n=numbering("a",c.get().first()-c.at(owner).first())
        [#super(n)#metadata((owner:owner,n:n,loc:f.location(),body:f.body)) <aps-tab-note>]
      }}
      let header=it.children.first(default:none)
      if f.caption!=none and header!=none and header.func()==table.header and not it.children.any(x=>x.func() in (table.hline,table.footer)){
        let token=("aps-first-table-header",f.location())
        let n=it.columns.len()
        let opts=it.fields();let cells=opts.remove("children");opts.insert("stroke",none)
        let space=table.cell(colspan:n,inset:0pt,box(height:1.05pt))
        let continued=table.cell(colspan:n,inset:0pt,context {
          let anchor=query(metadata).find(x=>x.value==token)
          metadata(token)
          if anchor!=none and here().page()>anchor.location().page(){
            block(width:100%,inset:(bottom:5pt),align(center,text(size:small)[TABLE #numbering(f.numbering,..f.counter.at(f.location())). (Continued).]))
          }
        })
        table(..opts,table.header(continued,table.hline(stroke:.4pt),space,table.hline(stroke:.4pt),..header.children,table.hline(stroke:.4pt)),
          ..cells.slice(1),table.footer(table.hline(stroke:.4pt),space,table.hline(stroke:.4pt)))
      }else{block(sticky:true,{rule();v(1.05pt);rule()});it;rule();v(1.05pt);rule()}
    })
    if not floating {for t in query(<aps-tab-note>).filter(t=>t.value.owner==owner) {
      block(above:2pt, align(left,text(size:nd)[#super(t.value.n)#h(.2em)#t.value.body]))
    }}
  }}
  show figure.where(kind:table): f=>{
    let parts=oni-parts(f)
    if parts==none or parts.body.func()!=table {return f}
    let contents=block(width:100%,breakable:true,{
      if parts.captions!=none{parts.captions}
      table-layout(parts.body,f)
      if parts.note!=none{parts.note}
      parts.footnotes
    })
    if f.placement==none {contents}
    else {place(f.placement,scope:f.scope,float:true,contents)}
  }
  show raw: set text(font:mono-stack,size:small)
  show raw.where(block:true): oni-raw-block
  let byline(i,a)={
    let ar=if supaddr {split-addr(a).map(s=>str(addrs.position(x=>x==s)+1)).join(",")} else {""}
    let ni=notes.position(n=>n==i)
    let orcid=a.at("orcid",default:"")
    [#a.name#if ar!="" {super(ar)}#if ni!=none {super(mark(ni))}#if orcid!="" {super(link("https://orcid.org/"+orcid,[ iD]))}]
  }
  let byfoot()={
    if notes.len()>0 or (named and "author-note" in slots) {
      block(height:0pt,above:0pt,below:0pt,{
        for (j,i) in notes.enumerate() {
          let a=aa.at(i)
          let mail=a.at("email",default:"")
          let web=a.at("homepage",default:"")
          let at=a.at("present_address",default:"")
          let other=a.at("author_note",default:"")
          let sy=mark(j)
          footnote(numbering:_=>sy,[
            #if mail!="" {[#link("mailto:"+mail,mail)]}
            #if web!="" {[ #link(web)]}
            #if at!="" {[ Present address: #at.]}
            #if other!="" {[ #other]}
          ])
        }
        if named and "author-note" in slots {footnote(numbering:_=>mark(notes.len()),slots.at("author-note"))}
      })
    }
  }
  let front()={
    set par(leading:4pt,spacing:2pt,first-line-indent:0pt,justify:false)
    align(center,block(sticky:true,text(size:14.3pt,weight:"bold",meta.title)))
    if aa.len()>0 {
      v(20pt)
      if supaddr {
        align(center,block(sticky:true,text(size:fs,aa.enumerate().map(((i,a))=>byline(i,a)).join([, ],last:[ and ]))))
        if org!="" {align(center,text(size:fs)[(#org)])}
        for (i,s) in addrs.enumerate() {align(center,text(size:small,style:"italic")[#super(str(i+1))#s])}
      } else {
        let groups=aa.map(split-addr).dedup()
        for (j,g) in groups.enumerate() {
          if j>0 { v(17pt) }
          let people=aa.enumerate().filter(((i,a))=>split-addr(a)==g)
          align(center,block(sticky:g.len()>0,text(size:fs,people.map(((i,a))=>byline(i,a)).join([, ],last:[ and ]))))
          if g.len()>0 {align(center,text(size:12pt,style:"italic",split-addr(people.first().at(1)).join([; ])))}
        }
      }
    }
    if date!="" {v(10pt); align(center,text(size:small)[(Dated: #date)])}
  }
  let abstract()={
    if "abstract" in slots or meta.keywords_list.len()>0 {
      block(width:100%,{
        if "abstract" in slots {align(center,block(sticky:true,text(size:14.3pt)[Abstract])); v(6pt)}
        if "abstract" in slots {
          set text(size:small)
          set par(leading:12.95pt,first-line-indent:(amount:1em,all:true),justify:true)
          slots.abstract
        }
        if meta.keywords_list.len()>0 {
          v(13pt)
          text(size:10pt)[Keywords: #meta.keywords_list.join(", ")]
        }
      })
    }
  }
  front();pagebreak(weak:true);abstract();v(24pt);byfoot()
  counter(footnote).update(0)
  slots.body
  if "wide-equation" in slots{slots.at("wide-equation")}
  let sec(t,c)={heading(numbering:none,t);c}
  if named and "acknowledgements" in slots {sec([Acknowledgments],slots.acknowledgements)}
  if named and "author-contribution" in slots {sec([Author Contribution],slots.at("author-contribution"))}
  if named and "funding" in slots {sec([Funding],slots.funding)}
  if "competing-interests" in slots {sec([Competing Interests],slots.at("competing-interests"))}
  if "data-availability" in slots {sec([Data Availability],slots.at("data-availability"))}
  if "ai-declaration" in slots {sec([AI Use Disclosure],slots.at("ai-declaration"))}
  if "appendix" in slots {
    let doc=slots.appendix
    let parts=if doc.func()==[].func() {doc.children} else {(doc,)}
    let n=parts.filter(p=>p.func()==heading and p.depth==1).len()
    let i=0
    counter(heading).update(0)
    if n==0{
      heading(supplement:[Appendix],numbering:none)[Appendix]
      counter(math.equation).update(0)
    }
    for p in parts {
      if p.func()==heading and p.depth==1 {
        i+=1
        let suf=if n>1 {[ #numbering("A",i)]} else {[]}
        labelled-heading(p,heading(supplement:[Appendix],numbering:none,[Appendix#suf: #p.body]))
        counter(math.equation).update(0)
      } else {
        let l=if i>0 {i} else {1}
        set heading(numbering:(..v)=>numbering(if v.pos().len()==2 {"1."} else {"a."},v.pos().last()))
        set math.equation(numbering:q=>[(#numbering("A1",l,q))])
        p
      }
    }
  }
  if "landscape" in slots {page(flipped:true,columns:1,slots.landscape)}
  if slots.bibliography!=none {
    v(21pt)
    render-bib(slots.bibliography,size:small,leading:11pt,entry-spacing:9pt)
  }
}
