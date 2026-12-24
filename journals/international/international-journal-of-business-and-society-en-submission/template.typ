#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",(),[])
  let private=get("is_blind")==true
  let authors=if private{()}else{get("authors",d:())}
  let own(a)=a.at("affiliation_list",default:()).filter(u=>has(u.name))
  let pool=authors.map(own).flatten()
  let ids=pool.map(u=>u.name).dedup()
  let addr(k)={
    let u=pool.find(x=>x.name==k and has(x.at("name_en",default:"")))
    if u==none{k}else{u.name_en}
  }
  let nm(a)=if has(a.at("name_en",default:"")){a.name_en}else{a.name}
  let mail(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  let size=11pt
  let pitch=12.65pt
  let kind=<ijbs-endnote>
  let dest(i)=label("ijbs-endnote-"+str(i))
  set page(width:170mm,height:229mm,margin:(x:16mm,top:19mm,bottom:37mm),header:none,numbering:"1",number-align:center+bottom)
  set document(title:meta.title,author:authors.map(nm))
  set text(font:latin-serif,size:size,top-edge:size,bottom-edge:0pt,lang:"en")
  set par(justify:true,first-line-indent:0pt,leading:pitch - size,spacing:2*pitch - size)
  let label1(title)=block(width:100%,above:pitch,below:pitch,sticky:true,
    align(center,text(size:11pt,top-edge:11pt,weight:"bold",upper(title))))
  set heading(numbering:"1.1.")
  show heading:hd=>block(width:100%,above:pitch,below:pitch,sticky:true,{
    set par(justify:false)
    set text(size:11pt,top-edge:11pt,weight:"bold")
    let literal=hd.body.has("text") and hd.body.text.match(regex("^[0-9]+(\\.[0-9]+)*\\.?\\s"))!=none
    let n=if hd.numbering!=none and not literal {[#counter(heading).display(hd.numbering)#h(6pt)]}else{[]}
    if hd.level==1 {align(center,n+upper(hd.body))}
    else{align(left,n+emph(hd.body))}
  })
  set math.equation(numbering:"(1)")
  show figure.caption: set text(size:10pt,top-edge:10pt)
  show figure.caption: set par(justify:false,first-line-indent:0pt)
  set figure.caption(position:top, separator:[. ])
  show figure.where(kind:image): it=>{show grid:g=>block(breakable:false,sticky:true,g);it}
  show table.cell: set text(size:10pt,top-edge:10pt)
  set table(stroke:none,inset:(x:4pt,y:2pt))
  set footnote(numbering:"1")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:e=>if e.note.numbering=="1" {[]}else{
    set text(size:10pt,top-edge:10pt)
    set par(justify:false,spacing:1.5pt,leading:1.5pt)
    e
  }
  v(13mm,weak:false)
  block(width:100%,below:16.1pt,sticky:true,{
    set par(justify:false,leading:2.1pt,spacing:2.1pt)
    align(center,text(size:14pt,top-edge:14pt,weight:"bold",upper(meta.title)))
  })
  if authors.len()>0 {
    for (i,a) in authors.enumerate() {
      let keys=own(a).map(u=>u.name).dedup()
      let e=a.at("email",default:"")
      let corr=a.at("corresponding",default:false)==true
      let addresses=keys.map(addr).join("; ")
      let contact=()
      if has(addresses){contact.push(addresses)}
      if corr and has(get("corresponding_postal_address")){contact.push(get("corresponding_postal_address"))}
      if has(e){contact.push(mail(e))}
      if has(a.at("phone",default:"")){contact.push(a.phone)}
      else if corr and has(get("corresponding_phone")){contact.push(get("corresponding_phone"))}
      block(width:100%,below:13.8pt,sticky:false,{
        set par(justify:false,leading:1.8pt,spacing:1.8pt)
        align(center,text(size:12pt,top-edge:12pt,[
          #strong(nm(a))#if corr and contact.len()>0 {
            footnote(numbering:_=>"♣",[*Corresponding author:* #contact.join("; ")])
          }
          #if has(addresses) {linebreak();emph(addresses)}
        ]))
      })
    }
  }
  if "abstract" in slots {
    label1([Abstract])
    slots.abstract
  }
  let kw=get("keywords_list",d:())
  if kw.len()>0 {block(width:100%,above:pitch,below:pitch,[*Keywords:* #kw.join(", ")])}
  {
    show footnote:n=>context {
      let j=query(selector(kind).before(here(),inclusive:false)).len()+1
      [#metadata(n.body)#kind#super(link(dest(j),str(j)))]
    }
    slots.body
    if "appendix" in slots {slots.appendix}
  }
  if not private and ("acknowledgements" in slots or has(get("funding_statement"))) {
    label1([Acknowledgement])
    if "acknowledgements" in slots{slots.acknowledgements}
    if has(get("funding_statement")){get("funding_statement")}
  }
  context {
    let n=query(kind)
    if n.len()>0 {
      label1([Endnotes])
      set text(size:10pt,top-edge:10pt)
      set par(spacing:1.5pt,leading:1.5pt,justify:false)
      for (i,e) in n.enumerate() {
        [#metadata(none)#dest(i+1)#link(e.location(),str(i+1)+".") #e.value]
        parbreak()
      }
    }
  }
  if has(get("ai_disclosure")) {
    label1([Declaration of Generative AI and AI-Assisted Technologies])
    get("ai_disclosure")
  }
  let entries=slots.at("bib_entries",default:())
  if slots.at("bibliography",default:none) not in (none,[]){
    label1([References])
    slots.at("bib_manual", default: none)
      if entries.len()>0 {
      oni-bib-default(mode:"hanging",entries:entries,hanging-indent:.2in,leading:1.65pt,entry-spacing:1.65pt)
    }
  }
}
