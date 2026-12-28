#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(layout:p=>{
    if p.above{
      p.words
      if p.title!=none{
        block(width:100%,sticky:true,below:5pt,{
          set par(first-line-indent:0pt,justify:false)
          align(right,p.number)
          align(center,p.title)
          if p.translated!=none{align(center,p.translated)}
        })
      }
      p.body
    }else{p.body;p.captions}
    if p.note!=none{block(above:4pt,p.note)}
    p.footnotes
  })
  let s(k)=slots.at(k,default:[])
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ])
  let au=if meta.is_blind{()}else{meta.authors}
  let affs=au.map(a=>a.at("affiliation",default:"")).filter(has).dedup()
  let mode=meta.at("export_part",default:"Manuscript")
  let idx=au.position(a=>a.at("corresponding",default:false))
  let idx=if idx==none{0}else{idx}
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(top:20mm,bottom:25mm,x:12.7mm),numbering:"1")
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(justify:true,first-line-indent:(amount:6mm,all:true),leading:8.7pt,spacing:8.7pt)
  set par.line(numbering:"1",numbering-scope:"document") if mode=="Manuscript" and meta.at("line_numbers",default:true)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(sticky:true,above:15pt,below:8.7pt)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set figure.caption(separator:[. ])
  show figure.caption: it => context {
    if it.kind == image {
      let cap = if it.numbering == none { it.body } else { [Fig. #it.counter.display(it.numbering). #it.body] }
      let width = measure(cap).width
      block(width: 100%, {
        set par(first-line-indent: 0pt, justify: false, leading: 8.7pt)
        align(if width <= 184.6mm { center } else { left }, cap)
      })
    } else { align(center, it) }
  }
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:8.7pt)
  show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
  show figure:set block(above:9pt,below:9pt)
  set table(align:left+top,stroke:.5pt)
  show table.cell:set par(first-line-indent:0pt,justify:false,leading:4pt)
  set math.equation(numbering:"(1)")
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  let field(n,b)=if has(b){heading(level:1,numbering:none,n);b}
  let contact()={
    if au.len()>0{
      let a=au.find(a=>a.at("corresponding",default:false))
      if a==none{a=au.first()}
      let degree=g("corresponding_degree")
      let addr=g("correspondence_address")
      let em=a.at("email",default:"")
      let org=a.at("affiliation",default:"")
      [#if has(degree){[#degree ]}#a.name#if has(addr){[, #addr]}else if has(org){[, #org]}#if has(em){[, #em]}]
    }
    if has(s("funding")){parbreak();[Funding: #s("funding")]}
  }
  {
    set par(first-line-indent:0pt,justify:false,leading:8.7pt,spacing:8.7pt)
    align(left,strong(g("paper_type")))
    align(center,text(size:16pt,weight:"bold",meta.title))
    if au.len()>0{
      align(center,text(weight:"bold",{
        for (i,a) in au.enumerate(){
          a.name
          let af=a.at("affiliation",default:"")
          if has(af) and affs.len()>1{super(str(affs.position(x=>x==af)+1))}
          if i==idx and mode=="Manuscript"{footnote(numbering:"*",contact())}
          if i < au.len()-1{[, ]}
        }
      }))
      for (i,af) in affs.enumerate(){align(center,[#if affs.len()>1{super(str(i+1))} #af])}
    }
  }
  counter(footnote).update(0)
  if mode=="Cover letter"{
    field([Cover letter],s("cover-letter"))
  }else{
    if has(s("abstract")){
      align(center,strong([Abstract]))
      s("abstract")
    }
    if meta.keywords_list.len()>0{
      parbreak()
      [*Keywords:* #meta.keywords_list.join(", ")]
    }
    field([Introduction],s("introduction"))
    s("body")
    field([Conclusions],s("conclusion"))
    s("figures")
    s("tables")
    s("figure-legends")
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>block(width:100%,sticky:true,above:15pt,below:8.7pt,upper([
        #h.supplement #context numbering(h.numbering,..counter(heading).at(h.location())): #h.body
      ]))
      let nr(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:nr)
      show figure.where(kind:table):set figure(numbering:nr)
      set math.equation(numbering:n=>[(#nr(n))])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        h
      }
      s("appendix")
    }
    field([Supplementary materials],s("supplementary-material"))
    if not meta.is_blind{
      field([Author contributions],s("author-contributions"))
      field([Acknowledgments],s("acknowledgements"))
      field([Author note],s("author-note"))
      if au.len()==0{field([Funding],s("funding"))}
    }
    field([Conflicts of interest],s("competing-interests"))
    field([Ethics],s("ethics-statement"))
    field([Data availability],s("data-availability"))
    if not meta.is_blind and has(s("cover-letter")){block(above:8pt)[The cover letter is available from Export part → Cover letter.]}
    if has(s("bibliography")) or has(slots.at("bib_manual",default:none)){
      heading([References])
      let manual=slots.at("bib_manual",default:none)
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:8.7pt)}
      else if has(manual){manual}
    }
  }
}
