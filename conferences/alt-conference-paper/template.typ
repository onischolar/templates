#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-use": slots.at("ai-use-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let title=meta.title
  let conf=if has(get("conference_name")){get("conference_name")}else{"International Conference on Algorithmic Learning Theory"}
  let yr=get("event_year")
  let vol=if has(get("volume")){get("volume")}else{"TBD"}
  let short=if has(get("short_title")){get("short_title")}else{title}
  let auth-head=if meta.is_blind{"author names withheld"}else if has(get("short_authors")){get("short_authors")}else{authors.map(a=>a.name.split(" ").last()).join(" ")}
  let fs=if get("font_size")=="10"{10pt}else if get("font_size")=="12"{12pt}else{11pt}
  set document(title:title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:(x:1.25in,y:1.25in),header-ascent:42pt,footer-descent:24pt,
    header:context {
      let pn=counter(page).get().first()
      if pn==1{
        set text(size:8pt)
        grid(columns:(1fr,1fr),column-gutter:8pt,align:(left,right),
          [Proceedings of Machine Learning Research vol #vol#if has(get("article_pages")){[:#get("article_pages")]}#if has(yr){[, #yr]}],conf)
      }else{align(center,text(size:10pt,smallcaps(if calc.odd(pn){short}else{auth-head})))}
    },
    footer:context {
      if counter(page).get().first()==1{
        if not meta.is_blind and has(get("copyright_line")){text(size:8pt,get("copyright_line"))}
        else if has(yr){text(size:8pt,[© #yr #if meta.is_blind{[author names withheld]}else{authors.map(a=>a.name).join(", ")}.])}
      }else{align(center,text(size:fs,counter(page).display("1")))}
    })
  set text(font:latin-serif,size:fs,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:17pt,all:false),leading:fs*.235,spacing:fs*.235)
  set heading(numbering:"1.1.")
  show heading: set text(weight:"bold",size:fs)
  show heading: set block(above:13pt,below:6pt,sticky:true)
  show heading: set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set text(size:fs+1pt)
  show heading.where(level:1):set block(above:17pt,below:7pt)
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4):it=>strong[#it.body. ]
  show heading.where(level:5).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):it=>emph(strong[#it.body. ])
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set heading(numbering:none)
  show figure.caption:set par(first-line-indent:0pt,justify:false,hanging-indent:40pt,leading:fs*.235)
  show figure.caption: it => context {
    let label=if it.numbering==none{[]}else{[#it.supplement #it.counter.display(it.numbering)#it.separator]}
    let cap=[#label#it.body]
    if measure(cap,width:432pt).height<=measure([X],width:432pt).height+0.5pt{align(center,it)}else{
      align(left,par(first-line-indent:0pt,hanging-indent:measure(label).width,justify:false,cap))
    }
  }
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:10pt)
  show figure:set block(above:9pt,below:9pt)
  show table.cell:set par(first-line-indent:0pt)
  show footnote.entry:set text(size:fs - 2pt)
  show footnote.entry:set par(first-line-indent:0pt)
  set footnote.entry(clearance:6pt,gap:3pt)
  if has(title){block(width:100%,below:22pt,align(center,text(size:fs+3.35pt,weight:"bold",title)))}
  if meta.is_blind and has(title){
    block(width:100%,below:18pt,strong[author names withheld])
    block(width:100%,below:18pt,text(size:fs - 1pt,[*Editor:* Under Review for ALT#if has(yr){[ #yr]}]))
  }else if authors.len()>0{
    let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(has).join("; ")
    let groups=authors.map(units).dedup()
    for u in groups{
      set par(first-line-indent:0pt,justify:false,leading:2.6pt,spacing:2pt)
      let people=authors.filter(a=>units(a)==u)
      let name-contact(a)=[#strong(a.name)#if has(a.at("email",default:"")){h(9pt);text(size:fs - 1pt,smallcaps(a.email))}]
      block(width:100%,below:8pt,{
        people.map(name-contact).join([ and ])
        if has(u){linebreak();text(size:fs - 1pt,style:"italic",u)}
      })
    }
    if has(get("editors")){block(width:100%,above:12pt,below:12pt,text(size:fs - 1pt,[*Editors:* #get("editors")]))}
  }
  if has(s("abstract")) or meta.keywords_list.len()>0{
    block(width:100%,inset:(x:20pt),above:12pt,below:10pt,{
      set text(size:fs - 1pt)
      set par(first-line-indent:0pt,justify:true,leading:2pt,spacing:3pt)
      if has(s("abstract")){
        align(center,text(size:fs+1pt,weight:"bold")[Abstract])
        v(3pt)
        s("abstract")
      }
      if meta.keywords_list.len()>0{block(above:4pt,[*Keywords:* #meta.keywords_list.join(", ")])}
    })
  }
  oni-run-in-headings(slots.body,levels:(4,5,6,7,8,9))
  if has(s("ai-use")){heading(numbering:none)[AI Disclosure];s("ai-use")}
  if not meta.is_blind and has(s("acknowledgements")){heading(numbering:none)[Acknowledgments];s("acknowledgements")}
  if has(s("bibliography")){
    heading(numbering:none)[References]
    render-bib(s("bibliography"),size:fs,leading:fs*.235,entry-spacing:fs*.48,hanging-indent:15pt)
  }else if has(s("bib_manual")){
    heading(numbering:none)[References]
    s("bib_manual")
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:[Appendix])
    oni-run-in-headings(s("appendix"),levels:(4,5,6,7,8,9))
  }
}
