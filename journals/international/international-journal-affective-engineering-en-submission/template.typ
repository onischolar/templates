
#import "/__oni__/prelude.typ": latin-serif, latin-sans
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:), slots: (:)) = {
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in ("",none,[],())
  let blind=g("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let name(a)=if has(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let units=aa.map(af).flatten()
  let keys=units.map(u=>u.name).dedup()
  let unit(k)={
    let u=units.find(u=>u.name==k and has(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let serif=latin-serif
  let sans=latin-sans.at(2)
  let n=10pt
  let vtext(b,s:n)=text(font:serif,size:s,top-edge:s,bottom-edge:0pt,b)
  let lead=4pt
  set document(title:meta.title,author:aa.map(name))
  set footnote.entry(separator:none)
  show footnote.entry: _ => none
  set page(paper:"a4",margin:(top:25mm,bottom:24mm,x:20mm),
    footer-descent:26.44pt,footer:context align(center,vtext(str(counter(page).get().first()),s:10.5pt)))
  set text(font:serif,size:n,top-edge:n,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:(amount:8.5pt,all:true),justify:true,leading:lead,spacing:lead)
  set heading(numbering:(..xs)=>{
    let values=xs.pos()
    values.map(str).join(".")+if values.len()==1 {"."}
  })
  let head(b,s:12pt,a:14pt,g:2pt)=block(width:100%,above:a,below:g,sticky:true,{
    set par(first-line-indent:0pt,justify:false)
    strong(vtext(b,s:s))
  })
  show heading:it=>context head({
    if it.numbering!=none {counter(heading).display(it.numbering); h(.5em)}
    it.body
  },s:if it.level==1 {12pt} else {10pt},a:if it.level==1 {14pt} else {10pt},
    g:if it.level==1 {2pt} else {4pt})
  set math.equation(numbering:"(1)",number-align:right+bottom)
  show ref:it=>{
    let x=it.element
    if x!=none and x.func()==math.equation and x.numbering!=none {
      link(it.target,[Eq. #numbering(x.numbering,counter(math.equation).at(x.location()).first())])
    } else {it}
  }
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):f=>{
    let t=if f.body.func()==table{f.body}else if f.body.func()==[].func(){f.body.children.find(x=>x.func()==table)}else{none}
    if t!=none and t.children.len()<=1+t.columns.len()*3{f}else{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        show block:set block(breakable:true)
        f.body
      })
    }
  }
  set figure(gap:5pt)
  show figure:it=>context {
    if it.kind!=image {align(left,it)}
    else {
      let step=text.size + par.leading
      if it.placement==none {
        set align(left)
        block(width:100%,above:step,below:step,it)
      } else {
        set place(clearance:calc.max(step.to-absolute(),place.clearance.to-absolute()))
        align(left,it)
      }
    }
  }
  show figure.caption:it=>{
    set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
    align(left,vtext([#it.supplement #it.counter.display(it.numbering): #it.body],s:9pt))
  }
  show table:set text(size:8pt,top-edge:8pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:3pt,spacing:3pt)
  set table(inset:(x:4pt,y:3pt),stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)})
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  let flow(b,s:10pt,p:14pt,off:0pt,face:serif,just:false)=block(width:100%,above:0pt,below:0pt,{
    set text(font:face,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:off,justify:just,leading:p - s,spacing:p - s)
    b
  })
  v(6.05pt)
  flow(emph(meta.at("paper_type",default:"Original Article")),s:10pt,p:12pt,face:sans)
  v(14pt)
  flow(meta.title,s:18pt,p:20pt,face:sans)
  if aa.len()>0 {
    v(41.5pt)
    let aff-n(a)=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
    let authors=aa.map(a=>{
      let ix=aff-n(a)
      let corr=a.at("corresponding",default:false)
      [#name(a)#if ix.len()>0 or corr {super([#ix.join(",")#if corr [\*]])}]
    })
    flow(strong(authors.join([, ],last:[ and ])),s:10.5pt,p:13pt,face:sans)
    if keys.len()>0 or aa.any(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))) {
      v(15.75pt)
      pad(left:17pt,{
        for (i,k) in keys.enumerate() {
          flow([#super(str(i+1)) #unit(k)],s:9pt,p:11pt)
          v(2pt)
        }
        if keys.len()>0 {v(11pt)}
        for a in aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:""))) {
          flow([#super[\*] Corresponding author, E-mail: #email(a.email)],s:9pt,p:11pt)
          v(2pt)
        }
      })
    }
  }
  if "abstract" in slots or has(g("keywords_list")) {
    v(20pt)
    grid(columns:(170pt,1fr),{
      if not blind and has(g("preprint_note")) {pad(right:18pt,flow([#strong[Preprint:] #g("preprint_note")],s:7pt,p:8.05pt))}
    },block(width:100%,fill:rgb("#E9E8FC"),inset:(left:17.1pt,right:14.6pt,top:20pt,bottom:16pt),{ 
      let ab=slots.at("abstract",default:none)
      if ab!=none {
        show footnote: f => [(#f.body)]
        flow([#strong[Abstract:] #ab],s:9pt,p:11pt,just:true)
      }
      if has(g("keywords_list")) {
        if ab!=none {v(9pt)}
        flow([#strong[Keywords:] #g("keywords_list").join(", ")],s:9pt,p:11pt)
      }
    }))
    v(8pt)
  }
  let note-kind=<ijae-native-note>
  let key(i)=label("ijae-note-"+str(i))
  {
    show footnote: n=>context {
      let i=query(selector(note-kind).before(here(),inclusive:false)).len()+1
      [#metadata(n.body)#note-kind#super(link(key(i),str(i)))]
    }
    slots.body
    if "appendix" in slots {head([Appendix]);slots.appendix}
    if not blind {
      for (k,f) in (("ethics_statement","Ethics Statement"),("author_contributions","Author Contributions"),("funding_statement","Funding"),("competing_interests","Conflict of Interest"),("ai_declaration","AI Disclosure")) {
        if has(g(k)) {head(f);par(g(k))}
      }
      if "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
    }
  }
  context {
    let items=query(note-kind)
    if items.len()>0 {
      head([Notes])
      for (j,item) in items.enumerate() {
        block(width:100%,above:0pt,below:4pt,{
          set par(first-line-indent:0pt,hanging-indent:13pt)
          [#metadata(none)#key(j+1)#link(item.location(),str(j+1)+".") #item.value]
        })
      }
    }
  }
  if slots.bibliography not in (none,[],[ ]) {
    head([References])
    {
      set par(first-line-indent:0pt,justify:false,hanging-indent:14.2pt,leading:lead,spacing:lead)
      {
        slots.at("bib_manual", default: none)
        if slots.bib_entries.len()>0 {
          oni-bib-default(entries:slots.bib_entries,leading:lead,entry-spacing:lead)
        }
      }
    }
  }
}
