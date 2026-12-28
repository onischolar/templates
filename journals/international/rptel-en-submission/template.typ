#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let ok(v)=v not in ("",none,[])
  let mode = meta.at("output",default:"preview")
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  set document(title:meta.title,author:au.map(a=>a.name))
  let kw=meta.keywords_list.join(", ")
  let unit(a)=if ok(a.at("name_en",default:"")){a.name_en}else{a.name}
  let aff=au.map(a=>a.affiliation_list).flatten().map(unit).filter(ok).dedup()
  let ids(a)=a.affiliation_list.map(unit).filter(x=>x in aff).dedup().map(x=>str(aff.position(y=>x==y)+1))
  let line(c,n:12pt,a:left,above:0pt,below:0pt,sticky:false)=block(width:100%,above:above,below:below,sticky:sticky,{
    set par(first-line-indent:0pt,justify:false,leading:2.9pt,spacing:2.9pt)
    align(a,text(size:n,c))
  })
  if mode=="title-page" and meta.is_blind {block(width:100%,align(center,strong(meta.title)));return}
  if named{
    page(paper:"a4",margin:1in,{
      set text(font:latin-sans,size:11pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3.5pt,spacing:8pt,justify:false)
      let l(c, a:left, above:0pt, below:0pt, sticky:false)=line(c,n:11pt,a:a,above:above,below:below,sticky:sticky)
      let lab(c,above:0pt)=l(strong(c),above:above,below:11.5pt,sticky:true)
      l(strong([Research and Practice in Technology Enhanced Learning (RPTEL)]),a:center,below:11.5pt,sticky:true)
      l(strong([Title Page & Author Declarations]),a:center,below:11.5pt,sticky:true)
      lab([(A) Manuscript title])
      l(meta.title,below:34pt,sticky:true)
      lab([(B) Author list])
      let corr=g("corresponding_author")
      let by=au.map(a=>{
        let nums=ids(a)
        let mark=ok(corr) and a.name==corr
        [#a.name#if nums.len()>0 or mark{[ #super(nums.join(",")+if mark{"*"}else{""})]}]
      })
      if by.len()>0{
        let byline=if by.len()==1{by.first()}else{by.slice(0,-1).join([, ])+[ and ]+by.last()}
        l(byline,below:11.5pt)
      }
      if ok(g("correspondence_email")){l([#super("*")Correspondence: #g("correspondence_email")],below:11.5pt)}
      for (i,u) in aff.enumerate(){l([#super(str(i+1)) #u],below:11.5pt)}
      lab([(C) Author ethical declarations],above:34pt)
      for (field,label) in (
        ("author_info","(i) Authors’ information"),
        ("funding","(ii) Funding"),
        ("data_availability","(iii) Availability of data and material"),
        ("competing_interests","(iv) Competing interests"),
        ("ethics","(v) Statements on ethics"),
        ("contributions","(vi) Authors’ contributions"),
        ("acknowledgements","(vii) Acknowledgements"),
      ){
        let v=if field=="acknowledgements"{s(field)}else{g(field)}
        block(width:100%,above:8pt,below:8pt,breakable:true,[#label - #if ok(v){v}])
      }
      lab([(D) Manuscript abstract],above:34pt)
      if ok(s("abstract")){s("abstract")}
      lab([(E) Manuscript keywords],above:34pt)
      if ok(kw){l(kw)}
    })
  }
  if mode!="title-page"{
    let main-start=label("rptel-manuscript-start")
    let main-end=label("rptel-manuscript-end")
    page(paper:"a4",margin:1in,header-ascent:25pt,
      header:context {
        let q=query(main-start)
        let qe=query(main-end)
        if q.len()>0 and qe.len()>0{
          let first=q.first().location().page()
          let last=qe.last().location().page()
          line([Page #str(here().page() - first + 1) of #str(last - first + 1)],a:right)
        }
      },
    {
      set text(font:latin-serif,size:12pt,lang:"en",fill:black,top-edge:1em,bottom-edge:0pt)
      set par(first-line-indent:(amount:7.3pt,all:false),leading:2.9pt,spacing:8.4pt,justify:false)
      show heading: hd=>line(if hd.depth>=3{emph(strong(hd.body))}else{strong(hd.body)},
        n:if hd.depth==1{14pt}else if hd.depth==2{13pt}else{12pt},
        above:if hd.depth==1{20pt}else{19pt},below:11pt,sticky:true)
      show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
      show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
      set figure.caption(position:top)
      show figure.caption: c=>block(width:100%,above:12pt,below:5pt,sticky:c.kind==table,{
        set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt,justify:false)
        align(left,[#strong([#c.supplement #c.counter.display(c.numbering)])#linebreak()#c.body])
      })
      show figure.where(kind:image):f=>context {
        let gap=text.size+par.leading
        if f.placement==none{block(above:gap,below:gap,f)}
        else{set place(clearance:calc.max(gap.to-absolute(),place.clearance.to-absolute()));f}
      }
      show figure.where(kind:table):set block(breakable:true)
      set table(stroke:(x:none,y:.5pt),align:left+top)
      show table.cell:set par(first-line-indent:0pt,leading:2.9pt,justify:false)
      [#metadata(none)#main-start]
      line(strong(meta.title),n:20pt,below:34pt,sticky:true)
      if ok(s("abstract")){
        line(strong([Abstract]),below:11pt,sticky:true)
        block(width:100%,{
          set par(first-line-indent:0pt,leading:2.9pt,spacing:8.4pt,justify:false)
          s("abstract")
        })
      }
      if ok(kw){line([#strong[Keywords:] #kw],above:8pt)}
      if ok(s("body")){pagebreak(weak:true);s("body")}
      if ok(s("appendix")){heading(level:1)[Appendix];s("appendix")}
      if (slots.at("bibliography", default: none) not in (none, [], [ ])){
        heading(level:1)[References]
        render-bib(s("bibliography"),size:12pt,leading:3.2pt,hanging-indent:12.5pt,entry-spacing:3.4pt)
      }
      [#metadata(none)#main-end]
    })
  }
}
