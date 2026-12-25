#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}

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
  let font=("Book Antiqua",)+latin-serif
  let row(s,c,justify:false)={
    set text(font:font,size:s,top-edge:s,bottom-edge:0pt)
    set par(first-line-indent:0pt,spacing:13.65pt - s,leading:13.65pt - s,justify:justify)
    c
  }
  let pg-head=context {
    if counter(page).get().first()>1 {
      align(left,row(9pt,[#counter(page).display("1") #h(1fr) Mining Science]))
    }
  }
  set document(title:meta.title,author:aa.map(name))
  set page(width:515.9pt,height:728.5pt,margin:70.9pt,
    header:pg-head,header-ascent:36.4%,footer:none)
  set text(font:font,size:10pt,top-edge:10pt,bottom-edge:0pt,lang:"en")
  set par(leading:3.65pt,spacing:3.65pt,justify:true,first-line-indent:14.2pt)
  set heading(numbering:"1.1.")
  let hd(c,space:12pt)=block(width:100%,above:space,below:9.65pt,sticky:true,row(10pt,strong(c)))
  show heading:it=>context hd({
    if it.numbering!=none {
      let label=counter(heading).display(it.numbering)
      box(width: calc.max(21.25pt,measure(label).width+4pt),label)
    }
    it.body
  },space:if it.level==1 {12pt}else{6pt})
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:6pt)
  show figure.caption:it=>{
    let label=[#it.supplement #it.counter.display(it.numbering).]
    if it.kind==table {label=strong(label)}
    align(center,row(9pt,[#label #it.body]))
  }
  show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
  set table(stroke:none,inset:(x:5.4pt,y:2pt),align:center)
  show table:it=>{
    let f=it.fields()
    let cells=f.remove("children")
    let head=cells.at(0,default:none)
    if head!=none and head.func()==table.header and it.stroke==none and not cells.any(c=>c.func() in (table.hline,table.vline)) {
      table(..f,table.header(repeat:head.fields().at("repeat",default:true),table.hline(stroke:.5pt),
        ..head.children,table.hline(stroke:.5pt)),..cells.slice(1),table.hline(stroke:.5pt))
    } else {it}
  }
  set math.equation(numbering:"(1)",number-align:right+bottom)
  show footnote.entry:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,spacing:4pt,leading:4pt)
  block(width:100%,height:81pt,above:0pt,below:0pt,{
    let url="https://www.miningscience.pwr.edu.pl/"
    place(top+left,dx:15.3pt,dy:60.9pt,row(9pt,link(url,url)))
    place(top+left,dx:192.8pt,dy:1.4pt,
      block(width:181.2pt,align(center,row(9pt,[Mining Science]))))
    place(top+left,line(start:(192.8pt,0pt),end:(192.8pt,79.55pt),stroke:.5pt))
    place(top+left,line(start:(192.55pt,52.25pt),end:(374.1pt,52.25pt),stroke:.5pt))
    place(top+left,line(start:(0pt,80.75pt),end:(374.1pt,80.75pt),stroke:.5pt))
  })
  v(13.75pt)
  block(width:100%,above:0pt,below:0pt,{
    align(center,{
      set text(font:font,size:14pt,top-edge:14pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,spacing:3pt,leading:3pt,justify:false)
      strong(meta.title)
    })
    v(13.85pt)
    if aa.len()>0 {
      row(11pt,strong(aa.map(a=>{
        let ix=af(a).map(u=>str(keys.position(k=>k==u.name)+1)).dedup()
        [#name(a)#if ix.len()>0 {super(ix.join(","))}]
      }).join([, ])))
      v(6.1pt)
      for (i,k) in keys.enumerate() {
        row(8.5pt,[#super(str(i+1)) #unit(k)],justify:true);v(0pt)
      }
      let ca=aa.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if ca.len()>0 {v(5.35pt);row(8.5pt,[Corresponding author: #ca.map(a=>[#email(a.email) (#name(a))]).join([; ])]);v(7.5pt)}
      v(5pt)
    }
    if "abstract" in slots {
      block(width:100%,above:0pt,below:0pt,stroke:(top:.5pt,bottom:.5pt),inset:(top:4pt,bottom:4pt),
        row(10pt,[#strong[Abstract:] #slots.abstract],justify:true))
    }
    if has(g("keywords_list")) {
      v(6pt);row(10pt,[#strong(emph[Keywords:]) #g("keywords_list").join(", ")]);v(6pt)
    }
  })
  slots.body
  if not blind and ("acknowledgements" in slots or has(g("funding_statement"))) {
    hd([Acknowledgments])
    if "acknowledgements" in slots {slots.acknowledgements}
    if has(g("funding_statement")) {par(g("funding_statement"))}
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    hd([References])
    {
      set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:true)
      manual-and-structured-bib(slots,entries:slots.bib_entries,mode:"hanging",hanging-indent:14.2pt,leading:4pt,entry-spacing:4pt)
    }
  }
  if "appendix" in slots {slots.appendix}
}
