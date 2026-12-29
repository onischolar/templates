#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let ms=meta.lang_code=="ms"
  let l(a,b)=if ms{a}else{b}
  let combine(a,b)=if has(a) and has(b) and a!=b{a+parbreak()+b}else if has(a){a}else{b}
  let mode=m("export_mode",d:"main")
  let institutions=authors.map(a=>a.affiliation_list.map(u=>u.name)).flatten().filter(has).dedup()
  let affs(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  show:oni-academic-defaults
  show:oni-figures.with(layout:p=>{
    if p.above{
      p.words
      p.captions
      p.body
      if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
    }else{
      p.body
      if p.note!=none{block(width:100%,above:4pt,align(left,p.note))}
      p.captions
    }
    p.footnotes
    v(7pt)
  })
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:12.7mm,all:false),leading:1.8pt,spacing:1.8pt,justify:true)
  set heading(numbering:none)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,sticky:true,above:13.8pt,below:13.8pt)
  show heading:set text(size:12pt,weight:"bold")
  set page(paper:"us-letter",margin:25.4mm,header:context{
    set par(first-line-indent:0pt,justify:false)
    set text(size:9pt)
    [Geografia-Malaysian Journal of Society and Space#h(1fr)#counter(page).display("1")]
    linebreak()
    [e-ISSN 2682-7727]
  })
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  let title(t,size:14pt)=if has(t){block(width:100%,sticky:true,below:9pt,align(center,text(size:size,weight:"bold",t)))}
  let people(details:false)=if named and authors.len()>0{
    block(width:100%,above:6pt,below:6pt,align(center,{
      set par(first-line-indent:0pt,justify:false)
      for (i,a) in authors.enumerate(){
        if i>0{if i==authors.len()-1{l([ dan ],[ & ])}else{[, ]}}
        a.name
        let nums=affs(a).map(x=>str(institutions.position(y=>y==x)+1))
        if nums.len()>0{super(nums.join(","))}
        if a.at("corresponding",default:false){super("*")}
      }
      parbreak()
      for (i,u) in institutions.enumerate(){block(width:100%,above:0pt,below:2pt,[#super(str(i+1))#u])}
      let cor=authors.filter(a=>a.at("corresponding",default:false) and has(a.at("email",default:"")))
      if cor.len()>0{block(width:100%,above:6pt,below:2pt,emph([#l([Pengarang Koresponden],[Correspondence]): #cor.map(a=>a.name+" ("+a.email+")").join("; ")]))}
      if details{
        for a in authors{
          if has(a.at("email",default:"")){block(width:100%,above:2pt,below:2pt,[#a.name: #a.email])}
        }
      }
    }))
  }
  title(meta.title)
  people()
  let keys=meta.keywords_list.join(", ")
  let abs(c,k,lab,kw)=if has(c) or has(k){
    set par(first-line-indent:0pt,justify:true)
    if has(c){block(width:100%,above:13.8pt,below:13.8pt,heading(numbering:none,lab));c;parbreak()}
    if has(k){block(width:100%,above:13.8pt,below:13.8pt,[#strong(kw) #k])}
  }
  let english=if ms{s("abstract-en")}else{combine(s("abstract"),s("abstract-en"))}
  let malay=if ms{combine(s("abstract"),s("abstract-ms"))}else{s("abstract-ms")}
  if ms{
    abs(malay,keys,[Abstrak],[Kata kunci:])
    title(m("title_other"))
    abs(english,m("keywords_other"),[Abstract],[Keywords:])
  }else{
    abs(english,keys,[Abstract],[Keywords:])
    title(m("title_other"))
    abs(malay,m("keywords_other"),[Abstrak],[Kata kunci:])
  }
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:l([Rajah],[Figure]))
  show figure.where(kind:table):set figure(supplement:l([Jadual],[Table]))
  show figure.caption:c=>context block(width:100%,sticky:c.kind==table,above:6pt,below:6pt,align(center,[
    #strong([#c.supplement #if c.numbering!=none{[#c.counter.display(c.numbering).]}]) #c.body
  ]))
  set table(align:left+top,inset:4pt)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
  set math.equation(numbering:"(1)")
  set footnote(numbering:"1")
  show footnote.entry:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  for k in ("body","figures","tables"){if has(s(k)){s(k);parbreak()}}
  if named{
    let a=(s("acknowledgements"),s("funding")).filter(has)
    if a.len()>0{heading(numbering:none,l([Penghargaan],[Acknowledgement]));a.join(parbreak())}
  }
  let ethics=if named{s("ethics-conflicts")}else{s("ethics-conflicts-blind")}
  if has(ethics){heading(numbering:none,l([Pernyataan Etika dan Konflik Kepentingan],[Ethics and conflict of interest statement]));ethics}
  if has(s("bibliography")){
    heading(numbering:none,l([Rujukan],[References]))
    render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:12.7mm)
  }
  if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..ns)=>if ns.pos().len()==1{[#l([Lampiran],[Appendix]) #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())},supplement:l([Lampiran],[Appendix]))
    show heading.where(level:1):h=>context{
      pagebreak(weak:true)
      block(width:100%,sticky:true,above:13.8pt,below:13.8pt,strong([#counter(heading).display(h.numbering). #h.body]))
    }
    let part(run)=if run.len()>0{context{
      let a=numbering("A",calc.max(1,counter(heading).get().first()))
      set figure(numbering:n=>a+str(n))
      set math.equation(numbering:n=>[(#a#n)])
      run.join()
    }}
    let parts=s("appendix").at("children",default:(s("appendix"),))
    let run=()
    if not parts.any(x=>x.func()==heading and x.depth==1){heading[ ]}
    for x in parts{
      if x.func()==heading and x.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        x
      }else{run.push(x)}
    }
    part(run)
  }
}
