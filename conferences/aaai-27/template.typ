#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-declaration": slots.at("ai-declaration-blind", default: none))} else {slots}
  let blind=meta.is_blind
  let venue=meta.at("venue",default:"aaai")
  let icwsm=venue=="icwsm"
  let aies=venue=="aies"
  let accepted=not blind and meta.at("aaai_accepted",default:false)
  let cc=accepted and meta.at("aaai_ccby",default:false)
  let checklist=not icwsm and not aies and meta.at("aaai_checklist",default:false)
  let aa=if blind or checklist {()} else {meta.authors}
  let serif=latin-serif
  let width=504pt
  let slug=if checklist or ((icwsm or aies) and blind) {[]} else if blind {
    [This is an anonymized submission for review purposes only. Distribution, citation, or public sharing of this manuscript is strictly prohibited. Copyright and publication details will appear in the final version if accepted.]
  } else if accepted and aies {
    meta.at("publication_notice",default:"")
  } else if accepted {
    [Copyright © 2027, Association for the Advancement of Artificial Intelligence (www.aaai.org). #if cc {[This work is published under the CC BY 4.0 license: #link("https://creativecommons.org/licenses/by/4.0/").]} else {[All rights reserved.]}]
  } else {[]}
  let eq(a)=a.at("equal_contribution",default:false)
  let co(a)=a.at("corresponding",default:false)
  let e=aa.any(eq); let c=aa.any(co)
  let corrmark=if e {"†"} else {"*"}
  let anmark=if e and c {"‡"} else if e or c {"†"} else {"*"}
  let tnmark=if "author-note" in slots {if e and c {"§"} else if e or c {"‡"} else {"†"}} else {anmark}
  let places(a)=a.at("affiliation_list",default:()).map(x=>if x.at("name_en",default:"")!=""{x.name_en}else{x.at("name",default:"")}).filter(x=>x!="")
  let aff=aa.map(places).flatten().dedup()
  let mail=aa.filter(a=>a.at("email",default:"")!="")
  let lead(_)=[] 
  let first-note=slug not in ([], "") or e or c or (not blind and ("author-note" in slots or "title-note" in slots))
  let metadata_title=if checklist {"Reproducibility Checklist"} else {meta.title}
  set document(title:metadata_title,author:aa.map(a=>a.name))
  set columns(gutter:27pt)
  set text(font:serif,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true)
  set par(first-line-indent:(amount:10pt,all:false),leading:if aies {2.96pt} else {4pt},spacing:4pt,justify:true)
  show regex("\\S{35,}"): t=>t.text.clusters().chunks(7).map(x=>x.join("")).join(sym.zws)
  show link: it=>it.body
  set heading(outlined:false,numbering:if meta.at("aaai_number_sections",default:false) {"1.1."} else {none})
  show heading: set text(size:12pt,weight:"bold")
  show heading.where(level:1): set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2): set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:10pt,below:4pt,sticky:true)
  show heading.where(level:1): set align(center)
  show heading.where(level:2): set text(size:10pt)
  let run-title(it)={
    let t=if it.body.fields().at("text",default:"").ends-with("."){it.body}else{[#it.body.]}
    [#text(size:10pt,weight:"bold",t)#h(1em)]
  }
  show heading.where(level:3):run-title
  show heading.where(level:4):run-title
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
  show quote.where(block:true): q=>block(inset:(x:10pt),{q.body;if q.attribution!=none {align(right,[— #q.attribution])}})
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e==none {it}
    else if e.func()==math.equation {numbering(e.numbering,..counter(math.equation).at(e.location()))}
    else if e.func()==figure and e.numbering!=none {[#e.supplement #numbering(e.numbering,..counter(figure.where(kind:e.kind)).at(e.location()))]}
    else if e.func()==heading {
      if e.numbering==none or e.level>=3 {link(e.location(),e.body)}
      else {
        let label=if e.numbering=="A.1" {[Appendix]}else{[Section]}
        [#label #numbering(e.numbering,..counter(heading).at(e.location()))]
      }
    }
    else {it}
  }
  set table(inset:(x:3.5pt,y:3pt),stroke:(_,y)=>(top:if y==0 {.5pt},bottom:if y==0 {.5pt}))
  show table: it=>if aies {it} else {align(center,block(breakable:true,stroke:(bottom:.5pt),it))}
  show table: set text(size:10pt)
  show table: set par(first-line-indent:0pt,leading:3pt)
  set figure.caption(position:bottom)
  show figure.where(kind:table): set figure.caption(position:bottom) if aies
  show figure.caption: set text(size:10pt)
  show figure.caption: set par(first-line-indent:0pt,leading:3.3pt)
  show figure.caption: it=>context {
    let cap=if it.numbering==none {it.body} else {[#it.supplement #it.counter.display(it.numbering)#": " #it.body]}
    layout(sz=>align(if measure(box(cap)).width<=sz.width {center} else {left},cap))
  }
  show figure.where(kind:table): f=>if aies {f} else {context {
    let caption=if f.caption==none {[]} else {
      let cap=[Table #numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location())): #f.caption.body]
      set text(size:10pt,weight:"regular");set par(first-line-indent:0pt,leading:3.3pt)
      block(above:5pt,layout(sz=>align(if measure(box(cap)).width<=sz.width {center} else {left},cap)))
    }
    let content=block(width:100%,breakable:f.placement==none,{f.body;caption})
    if f.placement==none {content}
    else {place(top+center,scope:f.scope,float:true,clearance:12pt,content)}
  }}
  show place.where(float:true,scope:"parent",alignment:auto): f=>place(top+center,scope:"parent",float:true,clearance:f.clearance,dx:f.dx,dy:f.dy,f.body)
  let additional={
    set align(left)
    set text(size:9pt)
    set par(leading:2.8pt,spacing:1.5pt,first-line-indent:0pt,justify:false)
    if e {block[#super("*")These authors contributed equally.]}
    if c {block[#super(corrmark)#if aa.filter(co).len()>1 {[Corresponding authors.]} else {[Corresponding author.]}]}
    if not blind and "title-note" in slots {block[#super(tnmark)#slots.at("title-note")]}
    if not blind and "author-note" in slots {block[#super(anmark)#slots.at("author-note")]}
    if slug not in ([], "") {v(2pt);block(slug)}
  }
  let fmark(f)=context super(numbering(f.numbering,..counter(footnote).at(f.location())))
  show footnote: f=>context {if f.numbering!=lead {fmark(f)}}
  let note-width=238.5pt
  let reserve()=measure(block(width:note-width,additional),width:note-width).height
  show footnote.entry: f=>context {
    let loc=here()
    set text(size:9pt)
    set par(leading:2.8pt,spacing:2pt,first-line-indent:0pt,justify:false)
    let first=first-note and not aies and loc.page()==1 and loc.position().x < 300pt
    if f.note.numbering==lead {block(height:if first {reserve()} else {0pt},above:0pt,below:0pt)}
    else {
      let normal=[#h(12.5pt)#fmark(f.note)#h(.25em)#f.note.body]
      move(dy:if first {-reserve()} else {0pt},normal)
    }
  }
  set page(paper:"us-letter",columns:2,margin:(left:54pt,right:54pt,top:54pt,bottom:90pt),
    header:none,footer:none,foreground:if first-note and not aies {context {
      if counter(page).get().first()==1 {
        place(bottom+left,dx:54pt,dy:-90pt,block(width:note-width,additional))
      }
    }} else {none})
  set footnote.entry(clearance:9pt,gap:3pt,separator:line(length:60pt,stroke:.5pt))
  show raw: set text(font:mono-stack,size:8pt)
  show raw.where(block:true): r=>block(width:100%,{
    line(length:100%,stroke:.5pt);v(2pt);r;v(2pt);line(length:100%,stroke:.5pt)
  })
  show figure.where(kind:"algorithm"): f=>place(top,scope:"column",float:true,clearance:12pt,f.body)
  let author(a)={
    let n=places(a).map(p=>str(aff.position(x=>x==p)+1)).join(",")
    let tail=n+if eq(a) {"*"} else {""}+if co(a) {corrmark} else {""}+if aa.first()==a and "author-note" in slots {anmark} else {""}
    [#a.name#if tail!="" {super(tail)}]
  }
  let front={
    set par(first-line-indent:0pt,leading:4pt,spacing:3pt,justify:false)
    if not checklist {v(43.5pt)}
    align(if checklist {left} else {center},block(sticky:not checklist,text(size:if checklist {12pt} else {14.4pt},weight:"bold",[#metadata_title#if not blind and "title-note" in slots {super(tnmark)}])))
    if not checklist {
      v(if blind {21.4pt} else {11pt})
      if blind {align(center,block(text(size:12pt,weight:"bold")[Anonymous submission]))}
      else if aa.len()>0 {
        align(center,block(sticky:aff.len()>0,text(size:12pt,weight:"bold",aa.map(author).join([, ]))))
        v(4pt)
        for (i,p) in aff.enumerate() {align(center,block[#super(str(i+1))#p])}
        if mail.len()>0 {
          align(center,block(mail.map(a=>link("mailto:"+a.email,a.email)).join([, ])))
        }
      }
    }
  }
  if meta.at("output_part",default:"article")=="supplement" {
    // Review supplementary PDF is anonymous and excludes the ordinary manuscript.
    set document(title:metadata_title,author:())
    align(center,block(sticky:true,below:12pt,text(size:14.4pt,weight:"bold",metadata_title)))
    align(center,block(sticky:true,below:12pt,strong[Supplementary Material]))
    if aies {
      if "supplementary-material" in slots {oni-run-in-headings(slots.at("supplementary-material"),levels:(3,4))}
      if "appendix" in slots {counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix]);oni-run-in-headings(slots.appendix,levels:(3,4))}
    } else {
    if "supplementary-material" in slots {oni-run-in-headings(slots.at("supplementary-material"),levels:(3,4))}
    else if "appendix" in slots {oni-run-in-headings(slots.appendix,levels:(3,4))}
    if slots.at("supplementary-material",default:none) not in (none,[],[ ]) and slots.at("appendix",default:none) not in (none,[],[ ]){block(width:100%,above:6pt,text(style:"italic")[The appendix remains in the Conference paper export; it is not included in this Separate supplement file.])}
    else {oni-run-in-headings(slots.body,levels:(3,4))}
    }
    if slots.bibliography != none {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:10pt,leading:3.4pt,entry-spacing:3pt,hanging-indent:0pt)
    }
    return
  }
  if checklist {
    heading(numbering:none)[Reproducibility Checklist]
    v(6pt);line(length:100%,stroke:.4pt)
    if "checklist-instructions" in slots {v(5pt);slots.at("checklist-instructions");v(6pt);line(length:100%,stroke:.4pt)}
    v(6pt)
    if "reproducibility-checklist" in slots {slots.at("reproducibility-checklist")} else {oni-run-in-headings(slots.body,levels:(3,4))}
    return
  } else { context {
    let h=measure(block(width:width,front),width:width).height
    if h>560pt {set page(columns:1);front}
    else {
      let content={front;v(if checklist {6pt} else {calc.max(12pt,162pt - h)})}
      place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,content))
    }
  }}
  if first-note and aies {
    place(bottom+left,scope:"column",float:true,clearance:6pt,block(width:100%,{line(length:60pt,stroke:.5pt);additional}))
  } else if first-note {
    block(height:0pt,above:0pt,below:0pt,footnote(numbering:lead,[]))
    counter(footnote).update(0)
  }
  if not checklist and "abstract" in slots {
    v(2pt)
    align(center,block(sticky:true,strong[Abstract]))
    v(5pt)
    block(inset:(x:10pt),{
      set text(size:9pt)
      set par(leading:if aies {2.76pt} else {2.75pt},first-line-indent:0pt,spacing:3pt)
      slots.abstract
    })
    v(9pt)
  }
  if "code-data-links" in slots {
    block({set par(first-line-indent:0pt,hanging-indent:10pt,spacing:2pt,justify:false);slots.at("code-data-links")})
  }
  oni-run-in-headings(slots.body,levels:(3,4))
  let sec(h,k,private:false)=if k in slots and (not private or not blind) {heading(numbering:none,h);slots.at(k)}
  let appendices()={
    if "appendix" in slots {
      counter(heading).update(0)
      set heading(numbering:"A.1")
      set heading(supplement:[Appendix]) if icwsm
      oni-run-in-headings(slots.appendix,levels:(3,4))
    }
  }
  if not icwsm and not aies {appendices()}
  place.flush()
  if aies and ("ethics-statement" in slots or "researcher-positionality" in slots or "adverse-impact" in slots) {pagebreak(weak:true)}
  sec([Ethical Statement],"ethics-statement")
  sec([Researcher Positionality],"researcher-positionality")
  sec([Adverse Impact Statement],"adverse-impact")
  sec([AI Use Disclosure],"ai-declaration")
  sec([Acknowledgments],"acknowledgements",private:true)
  if slots.bibliography != none {
    place.flush()
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:3.4pt,entry-spacing:3pt,hanging-indent:0pt)
  }
  if not aies and "supplementary-material" in slots and meta.at("aaai_allow_supplement",default:false) {
    heading(numbering:none)[Supplementary Material];slots.at("supplementary-material")
  }
  if not aies and slots.at("supplementary-material",default:none) not in (none,[],[ ]) and meta.at("aaai_allow_supplement",default:false)!=true { block(width:100%,above:6pt,text(style:"italic")[Supplementary material is not included in this article. Select Separate supplement to export it if the conference permits it.]) }
  if aies and (slots.at("appendix",default:none) not in (none,[],[ ]) or slots.at("supplementary-material",default:none) not in (none,[],[ ])) {
    block(width:100%,above:6pt,text(style:"italic")[AIES requires supplementary material and appendices as a separate upload. Select Separate supplement to export them.])
  }
  if icwsm {
    sec([Paper Checklist],"reproducibility-checklist")
    appendices()
  }
}
