#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}

#let oni-template(meta: (:),slots: (:))={
  let get(k)=meta.at(k,default:"")
  let filled(v)=v not in (none,"",[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let nm(a)=if filled(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>filled(u.name))
  let key=aa.map(a=>own(a).map(u=>u.name)).flatten().dedup()
  let units=aa.map(own).flatten()
  let name(u)=if filled(u.at("name_en",default:"")) {u.name_en} else {u.name}
  let units-en=key.map(k=>{
    let matching=units.filter(u=>u.name==k)
    let english=matching.find(u=>filled(u.at("name_en",default:"")))
    if english!=none {name(english)} else {name(matching.first())}
  })
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let iscorr(a)=a.at("corresponding",default:false)==true
  let alpha(i)=numbering("a",i+1)
  let note-id="learn-endnote-"
  let lead=1.5pt
  let tagged(body,size)=text(size:size,top-edge:size,bottom-edge:0pt,body)
  let tabwidth=36pt
  set document(title:meta.title,author:aa.map(nm))
  set text(font:("Garamond",)+latin-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(justify:true,leading:lead,spacing:lead,first-line-indent:(amount:tabwidth,all:true))
  set page(width:176mm,height:250mm,margin:(left:72pt,right:72pt,top:62pt,bottom:72pt))
  set heading(numbering:none)
  let head(body,level:1)=block(width:100%,above:13.5pt,below:13.5pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
    align(if level==1 {center} else {left},tagged(strong(if level==3 {emph(body)} else {body}),12pt))
  })
  show heading:it=>head(it.body,level:calc.min(it.level,3))
  show quote.where(block:true):it=>block(width:100%,inset:(x:20mm),above:11.9pt,below:11.9pt,{
    set text(size:10pt,top-edge:10pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
    it.body
    if it.attribution!=none {linebreak();it.attribution}
  })
  set figure(numbering:"1",gap:13.5pt)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  set figure.caption(position:top)
  show figure.caption:it=>block(width:176mm - 144pt,{
    set align(left)
    set par(first-line-indent:0pt,justify:false)
    block(width:100%,below:13.5pt,sticky:true,strong([#it.supplement #it.counter.display(it.numbering)]))
    emph(it.body)
  })
  show figure.where(kind:image):set block(above:13.5pt,below:13.5pt)
  show figure.where(kind:table):set block(above:13.5pt,below:13.5pt)
  set table(stroke:(x,y)=>if y==0 {(top:.5pt,bottom:.5pt)} else {none},inset:(x:5pt,y:4pt))
  show table: it=>block(breakable:true,stroke:(bottom:.5pt),it)
  show table:set text(size:10pt,top-edge:10pt)
  show table:set par(first-line-indent:0pt,justify:false,leading:2pt,spacing:2pt)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>none
  show footnote:n=>context {
    let i=query(footnote).position(x=>x.location()==n.location())
    if i!=none {super(link(label(note-id+str(i+1)),str(i+1)))}
  }

  v(-14pt)
  block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:1.4pt,spacing:1.4pt)
    tagged([LEARN Journal: Language Education and Acquisition Research Network],11pt)
    linebreak()
    tagged([ISSN: 2630-0672 (Print) | ISSN: 2672-9431 (Online)],11pt)
    v(20.3pt)
    block(width:100%,inset:(left:72pt),{
      tagged([Language Institute, Thammasat University],11pt)
      linebreak()
      tagged(link("https://so04.tci-thaijo.org/index.php/LEARN/index"),11pt)
    })
  })
  block(width:100%,above:18.7pt,below:16pt,sticky:true,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    tagged(strong(meta.title),16pt)
  })
  if aa.len()>0 {
    block(width:100%,below:15pt,{
      set par(first-line-indent:0pt,justify:false)
      strong(aa.map(a=>{
        let markers=own(a).map(u=>alpha(key.position(n=>n==u.name))).dedup().join(",")
        [#nm(a)#if markers!="" or iscorr(a) {super(markers+if iscorr(a) {if markers!="" {",*"} else {"*"}} else {""})}]
      }).join(", "))
    })
    block(width:100%,below:13.5pt,{
      set par(first-line-indent:0pt,justify:false)
      for (i,k) in key.enumerate() {
        let emails=aa.filter(a=>own(a).any(u=>u.name==k)).map(a=>a.at("email",default:"")).filter(filled).dedup()
        block(width:100%,below:0pt,[#super(alpha(i)) #if emails.len()>0 {[#emails.map(mail).join("; "), ]}#units-en.at(i)])
      }
      let emails=aa.filter(iscorr).map(a=>a.at("email",default:"")).filter(filled).dedup()
      if emails.len()>0 {block(width:100%)[#super("*") Corresponding author, #emails.map(mail).join("; ")]}
    })
  }
  let kw=meta.at("keywords_list",default:())
  if "abstract" in slots or kw.len()>0 {
    block(width:100%,inset:(left:83.7pt),below:13.5pt,{
      set par(first-line-indent:0pt,justify:true,leading:2.35pt,spacing:2.35pt)
      if "abstract" in slots {
        block(width:100%,below:12pt,sticky:true,align(center,strong[ABSTRACT]))
        block(width:100%,tagged(slots.abstract,11pt))
      }
      if kw.len()>0 {block(width:100%,above:12pt,tagged([#strong[Keywords:] #kw.join(", ")],11pt))}
    })
  }
  slots.body
  if not blind and "acknowledgements" in slots {head([Acknowledgements]);slots.acknowledgements}
  let biogs=aa.filter(a=>filled(a.at("biography",default:"")))
  if biogs.len()>0 {
    head([About the Author(s)])
    for a in biogs {block(width:100%)[#strong(nm(a))#strong[: ]#a.biography]}
  }
  context {
    let notes=query(footnote)
    if notes.len()>0 {
      head([Endnotes])
      for (i,n) in notes.enumerate() {
        block(width:100%,{
          set par(first-line-indent:0pt)
          [#h(tabwidth)#metadata(none)#label(note-id+str(i+1))#super(link(n.location(),str(i+1))) #n.body]
        })
      }
    }
  }
  let ai=get(if meta.is_blind{"ai_declaration_blind"}else{"ai_declaration"})
  if filled(ai) {
    head([Declaration of Generative AI and AI-Assisted Technologies in Manuscript Preparation])
    block(width:100%,ai)
  }
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
    head([References])
    manual-and-structured-bib(slots,mode:"grid",entries:slots.bib_entries,leading:lead,entry-spacing:lead)
  }
  if "appendix" in slots {
    if get("appendix_labels_provided")!=true {head([Appendix])}
    slots.appendix
  }
}
