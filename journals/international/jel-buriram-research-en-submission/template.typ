#import "/__oni__/prelude.typ": latin-serif
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let get(k)=meta.at(k,default:"")
  let have(v)=v not in ("",none,[],())
  let blind=get("is_blind")==true
  let aa=if blind {()} else {meta.at("authors",default:())}
  let af(a)=a.at("affiliation_list",default:()).filter(u=>have(u.name))
  let all=aa.map(af).flatten()
  let uni=all.map(u=>u.name).dedup()
  let unit(k)={
    let u=all.find(u=>u.name==k and have(u.at("name_en",default:"")))
    if u==none {k} else {u.name_en}
  }
  let nm(a)=if have(a.at("name_en",default:"")) {a.name_en} else {a.name}
  let ser=latin-serif
  let pt10(c)={
    set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
    set par(leading:3.22pt,spacing:3.22pt,justify:false)
    c
  }
  let email(s)=link("mailto:"+s,s.replace(regex("[@._+-]"),m=>m.text+str(sym.zws)))
  set page(paper:"a4",margin:25.4mm)
  set document(title:meta.title,author:aa.map(nm))
  set text(font:ser,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"en")
  set par(leading:4.66pt,spacing:4.66pt,justify:true,first-line-indent:0pt)
  let title14(c)=text(size:14pt,top-edge:14pt,bottom-edge:0pt,weight:"bold",c)
  let head(c,top:16.66pt)=block(width:100%,above:top,below:4.66pt,sticky:true,align(left,title14(c)))
  set heading(numbering:(..n)=>if n.pos().len()>1 {numbering(if n.pos().len()==2 {"1."} else if n.pos().len()==3 {"a."} else {"i."},n.pos().last())})
  show heading:it=>{
    if it.level==1 {head(it.body)}
    else {
      block(width:100%,above:12pt,below:4.66pt,sticky:true,align(left,emph([
        #if it.numbering!=none {counter(heading).display(it.numbering); h(.26em)}#it.body
      ])))
    }
  }
  show ref:it=>{
    let e=it.element
    if it.form=="normal" and e!=none and e.func()==heading {link(e.location(),e.body)} else {it}
  }
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption:it=>block(width:100%,sticky:true,align(left,{
    set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
    set par(leading:3.55pt,spacing:3.55pt,justify:false)
    strong([#it.supplement#if it.numbering!=none {[ #it.counter.display(it.numbering)]}] )
    linebreak()
    emph(it.body)
  }))
  set table(inset:(x:5pt,y:2pt),stroke:(x:none,y:.5pt))
  show table:set text(size:11pt,top-edge:11pt,bottom-edge:0pt)
  show table:set par(justify:false,leading:4.66pt,spacing:4.66pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.22pt,spacing:3.22pt,justify:false)
  set footnote.entry(indent:0pt,clearance:10pt,gap:4pt,separator:line(length:40%,stroke:.5pt))
  v(5pt)
  align(center,title14(meta.title))
  if aa.len()>0 {
    v(16.66pt)
    let people=aa.map(a=>{
      let ids=af(a).map(u=>str(uni.position(k=>k==u.name)+1)).dedup().join(",")
      let corr=a.at("corresponding",default:false) and have(a.at("email",default:""))
      let oid=a.at("orcid",default:"")
      [
        #strong(nm(a))#if corr {
          footnote(numbering:(..n)=>[#ids\*],[Corresponding author.#linebreak()E-mail address: #email(a.email)])
        } else if ids!="" {super(ids)}
        #if have(oid) {
          let url=if oid.starts-with("https://orcid.org/") {oid} else {"https://orcid.org/"+oid}
          if url.match(regex("^https://orcid[.]org/[0-9]{4}-[0-9]{4}-[0-9]{4}-[0-9]{3}[0-9X]$"))!=none {
            h(.25em);link(url,text(size:8pt,oid.replace("https://orcid.org/","")))
          }
        }
      ]
    })
    align(center,pt10(people.join([, ])))
    counter(footnote).update(0)
    if uni.len()>0 {
      v(3.22pt)
      pt10({
        for (i,k) in uni.enumerate() {
          if i>0 {linebreak()}
          super(str(i+1));emph(unit(k))
        }
      })
    }
  }
  if "abstract" in slots {
    head([Abstract])
    slots.abstract
  }
  if have(get("keywords_list")) {
    v(16.66pt)
    title14([Keywords:]);[ ];get("keywords_list").sorted(key:x=>lower(x)).join(", ")
  }
  {set par(spacing:16.36pt);slots.body}
  if not blind and "acknowledgements" in slots {
    block(width:100%,above:16.66pt,below:4.66pt,sticky:true,strong[Acknowledgement])
    slots.acknowledgements
  }
  if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
    block(width:100%,above:16.66pt,below:4.66pt,sticky:true,strong[References])
    set par(justify:false)
    slots.at("bib_manual", default: none);oni-bib-default(entries:slots.bib_entries,mode:"hanging",hanging-indent:36pt,leading:4.66pt,entry-spacing:4.66pt)
  }
  if "appendix" in slots {set par(spacing:16.36pt);slots.appendix}
}
