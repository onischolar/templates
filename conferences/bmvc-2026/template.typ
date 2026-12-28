#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Truncate the running title at a full Latin word; CJK grapheme boundaries remain valid.
  let short-word(v, n, suffix: "") = {
    let c = v.clusters()
    if c.len() <= n { return v }
    let word = regex("[\\p{Latin}\\p{N}\\p{M}]")
    let k = calc.max(0, n)
    let boundary = k
    if k > 0 and c.at(k - 1).match(word) != none and c.at(k).match(word) != none {
      while k > 0 and c.at(k - 1).match(word) != none { k -= 1 }
    }
    while k > 0 and c.at(k - 1).match(regex("^\\s$")) != none { k -= 1 }
    if k == 0 {
      // An overlong initial token is omitted rather than split.
      let rest = c.slice(boundary).join("").replace(regex("^\\S+\\s*"), "")
      if rest != "" and rest != v { short-word(rest, n, suffix: suffix) } else { "" }
    } else { c.slice(0, k).join("") + suffix }
  }

  show:oni-academic-defaults
  let blind=meta.is_blind
  let aa=if blind{()}else{meta.authors}
  let s(k)=slots.at(k,default:none)
  let p(k,default:"")=meta.at(k,default:default)
  let blue=rgb("#001966")
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let aff=aa.map(units-of).flatten().dedup()
  let who=if blind or aa.len()==0{"AUTHOR(S)"}else{upper(aa.slice(0,if aa.len()>3{1}else{aa.len()}).map(a=>a.name.split(" ").last()).join(", "))+(if aa.len()>3{" et al."}else{""})}
  let raw-short=p("running_title")
  let short=if raw-short in ("",none){meta.title}else{raw-short}
  let cs=short.clusters()
  let short=if cs.len()>42{short-word(short, 41, suffix:"…")}else{short}
  let namehead=text(size:9pt,style:"italic")[#who: #upper(short)]
  let head=context {
    let f=text(size:9pt,weight:"bold",counter(page).display("1"))
    let odd=calc.odd(here().page())
    grid(columns:if odd{(1fr,auto)}else{(auto,1fr)},column-gutter:5pt,
      if odd{namehead}else{f},if odd{f}else{align(right,namehead)})
    v(3pt)
    line(length:100%,stroke:.5pt)
  }
  let ruler=context if blind{
    let n=here().page()
    let nums=stack(dir:ttb,spacing:0pt,..range(46).map(i=>{
      let x=str(46*(n - 1)+i)
      block(height:12.45pt,text(font:latin-sans,size:8pt,weight:"bold",fill:rgb("#b3b3ff"),"0"*calc.max(0,3 - x.len())+x))
    }))
    if calc.odd(n){place(top+left,dx:6pt,dy:32pt,nums)}
    else{place(top+right,dx:-3pt,dy:32pt,nums)}
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(width:408.5pt,height:617.7pt,margin:(inside:9mm,outside:6mm,top:32pt,bottom:5mm),
    header:head,background:ruler,header-ascent:10pt)
  set text(font:latin-serif,size:9pt,lang:"en",top-edge:.75em,bottom-edge:.15em)
  set par(justify:true,leading:2.9pt,spacing:3.8pt,first-line-indent:(amount:1.5em,all:false))
  set heading(numbering:"1.1")
  show heading:set text(font:latin-serif,size:11pt,fill:blue,weight:"bold")
  show heading.where(level:1):set text(size:13pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:9pt)
  show heading:set par(justify:false,first-line-indent:0pt)
  show heading:set block(above:10pt,below:5pt)
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:9pt,fill:blue)
  show figure.caption:set align(center)
  show figure.caption:set par(justify:false,first-line-indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt)
  set table(inset:(x:3pt,y:3pt))
  set par(first-line-indent:0pt) 
  v(10pt)
  block(width:100%,{
    set par(leading:5pt,spacing:5pt,justify:false)
    text(font:latin-sans,size:17.2pt,top-edge:.86em,bottom-edge:.14em,weight:"bold",fill:blue,meta.title)
  })
  v(12pt)
  if blind{
    let id=p("paper_id")
    align(center,text(font:latin-sans,size:10pt)[BMVC 2026 Submission#if id not in ("",none){[ \# #id]}])
    v(32pt)
  }else if aa.len()>0{
    let left=aa.map(a=>block(below:5pt,[
      #a.name#if units-of(a).len()>0{super(units-of(a).map(u=>str(aff.position(x=>x==u)+1)).join(","))}
      #let mail=a.at("email",default:"")
      #if mail!=""{linebreak();text(size:9pt,fill:blue,link("mailto:"+mail,mail))}
    ])).join()
    let right=aff.enumerate().map(((i,u))=>block(below:5pt,[#super(str(i+1))#h(.25em)#u])).join()
    text(font:latin-sans,size:10pt,grid(columns:(1fr,1fr),column-gutter:12pt,left,right))
  }
  v(9pt)
  line(length:100%,stroke:.5pt)
  v(8pt)
  footnote(numbering:n=>[],[© 2026. The copyright of this document resides with its authors.\ It may be distributed unchanged freely in print or electronic forms.])
  counter(footnote).update(0)
  if s("abstract") not in (none,[]){
    align(center,strong[Abstract])
    block(width:100%,inset:(x:25pt),{
      set par(first-line-indent:(amount:1.5em,all:true))
      s("abstract")
    })
  }
  set par(first-line-indent:(amount:1.5em,all:false))
  slots.body
  if s("appendix") not in (none,[]){counter(heading).update(0);set heading(numbering:"A.1", supplement: [Appendix]);s("appendix")}
  if not blind and s("acknowledgements") not in (none,[]){heading(numbering:none,[Acknowledgments]);s("acknowledgements")}
  if s("bibliography") not in (none,[]){
    heading(numbering:none,[References])
    let original = slots.bib_entries
    let labeled = original.map(e => e + (label: [\[#e.index\]]))
    let refs = slots.at("bib_manual", default: none)
    render-bib(refs, size: 9pt, leading: 2.9pt, entry-spacing: 4pt)
    if labeled.len()>0 {
      oni-bib-default(mode: "hanging", entries: labeled, leading: 2.9pt, entry-spacing: 4pt)
    }
  }
}
