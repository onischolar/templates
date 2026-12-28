#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let two = true
#let oni-template(meta: (:), slots: (:)) = {
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  let named=not meta.is_blind
  let aa=if named {meta.authors} else {()}
  let cm=latin-serif.slice(4)
  let fs=if two {10pt} else {12pt}
  let small=if two {9pt} else {10.9pt}
  let lead=if two {3.46pt} else {11.32pt}
  let width=if two {508pt} else {466pt}; let nd=if two {6pt} else {7pt}
  let indent=if two {10pt} else {15pt}; let side=if two {53.5pt} else {72pt}
  let split-addr(a)=a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")
  let addrs=aa.map(split-addr).flatten().dedup()
  let symbols=("*","†","‡","§","¶","‖")
  let bynote(a)=a.at("email",default:"")!="" or a.at("present_address",default:"")!="" or a.at("homepage",default:"")!="" or a.at("author_note",default:"")!=""
  let notes=aa.enumerate().filter(((i,a))=>bynote(a)).map(((i,a))=>i)
  let mark(i)=symbols.at(calc.rem(i,symbols.len()))*(1+calc.floor(i / symbols.len()))
  let org=meta.at("collaboration",default:"")
  let supaddr=meta.at("superscript_address",default:false) or aa.len()>5 or org.len()>0
  let date=meta.at("date",default:"")
  let stamp=if named {meta.at("preprint_number",default:"")} else {""}
  set document(title:meta.title,author:aa.map(a=>a.name))
  set columns(gutter:17.93pt)
  set page(paper:"us-letter",columns:if two {2} else {1},
    margin:(left:side,right:612pt - side - width,top:if two {52.1pt} else {72pt},bottom:if two {70.4pt} else {57pt}),
    header-ascent:if two {18pt} else {28pt},
    header:context {
      set text(font:cm,size:small)
      set par(first-line-indent:0pt)
      let p=counter(page).get().first()
      if p==1 and stamp!="" {align(right,stamp)}
      if p>1 and two {align(if calc.odd(p) {right} else {left},str(p))}
    },
    footer-descent:26pt,
    footer:context {
      set text(font:cm,size:fs)
      set par(first-line-indent:0pt)
      if not two {align(center,counter(page).display("1"))}
    })
  set text(font:cm,size:fs,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:indent,all:true),leading:lead,spacing:lead,justify:true)
  show regex("\\S{38,}"): it=>it.text.clusters().chunks(7).map(c=>c.join("")).join(sym.zws)
  show heading: set text(size:small,weight:"bold")
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(sticky:true,above:if two {16pt} else {18pt},below:if two {13pt} else {18pt})
  show heading: it=>context {
    let nums=counter(heading).at(it.location())
    let pref=if it.numbering==none {[]} else {[#numbering(it.numbering,..nums) #h(.6em)]}
    let title=if it.depth==1 and it.supplement!=[Appendix] {upper(it.body)} else {it.body}
    let content=if it.depth>=3 {emph([#pref#title])} else {[#pref#title]}
    align(if two and it.depth<=3 {center} else {left},
      block(inset:(left:if not two and it.depth>=2 or it.depth>=4 {indent} else {0pt}),content))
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
  show figure.caption: set par(leading:if two {4pt} else {9pt},first-line-indent:0pt,justify:false)
  show figure.caption: it=>context {
    let cap=if it.numbering==none {it.body} else {[#it.supplement #it.counter.display(it.numbering). #it.body]}
    layout(area=>align(if measure(cap).width<=area.width {center} else {left},cap))
  }
  set table(inset:(x:3pt,y:if two {2.4pt} else {4pt}),stroke:(_,y)=>(bottom:if y==0 {.4pt}))
  show table: set text(size:small)
  show table: set par(leading:if two {4pt} else {10pt},first-line-indent:0pt,justify:false)
  let aps-table(it,floating:false)=context {
    let owner=here()
    let initial=counter(footnote).at(owner).first()
    let c=counter("aps-table-note")
    let rule()=line(length:100%,stroke:.4pt)
    block(width:100%,breakable:true,{
      set footnote(numbering:if floating {n=>numbering("a",calc.max(1,n - initial))}else{"1"})
      show footnote: f=>context {c.step();context {
        let n=numbering("a",c.get().first()-c.at(owner).first())
        [#super(n)#metadata((owner:owner,n:n,loc:f.location(),body:f.body)) <aps-tab-note>]
      }}
      rule(); v(1.05pt); rule(); it; rule(); v(1.05pt); rule()
    })
    if not floating {for t in query(<aps-tab-note>).filter(t=>t.value.owner==owner) {
      block(above:2pt, align(left,text(size:nd)[#super(t.value.n)#h(.2em)#t.value.body]))
    }}
  }
  show figure.where(kind:table): f=>{
    show table: t=>aps-table(t,floating:f.scope=="parent" and f.placement!=none)
    f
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
    align(center,block(sticky:true,text(size:if two {12pt} else {14.3pt},weight:"bold",meta.title)))
    if aa.len()>0 {
      v(if two {13pt} else {20pt})
      if supaddr {
        align(center,block(sticky:true,text(size:fs,aa.enumerate().map(((i,a))=>byline(i,a)).join([, ],last:[ and ]))))
        if org.len()>0 {align(center,text(size:fs)[(#org)])}
        for (i,s) in addrs.enumerate() {align(center,text(size:small,style:"italic")[#super(str(i+1))#s])}
      } else {
        let groups=aa.map(split-addr).dedup()
        for (j,g) in groups.enumerate() {
          if j>0 { v(if two {8pt} else {17pt}) }
          let people=aa.enumerate().filter(((i,a))=>split-addr(a)==g)
          align(center,block(sticky:g.len()>0,text(size:fs,people.map(((i,a))=>byline(i,a)).join([, ],last:[ and ]))))
          if g.len()>0 {align(center,text(size:if two {9pt} else {12pt},style:"italic",split-addr(people.first().at(1)).join([; ])))}
        }
      }
    }
    if date!="" {v(if two {5pt} else {10pt}); align(center,text(size:small)[(Dated: #date)])}
  }
  let abstract()={
    if "abstract" in slots or meta.keywords_list.len()>0 {
      block(width:100%,inset:(x:if two {54.8pt} else {0pt}),{
        if not two and "abstract" in slots {align(center,block(sticky:true,text(size:14.3pt)[Abstract])); v(6pt)}
        if "abstract" in slots {
          set text(size:small)
          set par(leading:if two {3.26pt} else {12.95pt},first-line-indent:(amount:1em,all:true),justify:true)
          slots.abstract
        }
        if meta.keywords_list.len()>0 {
          v(if two {7pt} else {13pt})
          text(size:if two {8pt} else {10pt})[Keywords: #meta.keywords_list.join(", ")]
        }
      })
    }
  }
  if two {
    let header={front();v(9pt);abstract();v(13pt)}
    context {
      if measure(header,width:width).height>170mm {set page(columns:1);header;byfoot()}
      else {place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,header));byfoot()}
    }
  } else {
    front(); pagebreak(weak:true); abstract(); v(24pt); byfoot()
  }
  counter(footnote).update(0)
  slots.body
  if "wide-equation" in slots {
    let wide=slots.at("wide-equation")
    if two {place(top+left,scope:"parent",float:true,block(width:100%,wide))} else {wide}
  }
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
        keep-label(p,heading(supplement:[Appendix],numbering:none,[Appendix#suf: #p.body]))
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
    v(if two {15pt} else {21pt})
    render-bib(slots.bibliography,size:small,leading:if two {4.5pt} else {11pt},entry-spacing:if two {2pt} else {9pt})
  }
}
