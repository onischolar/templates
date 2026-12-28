#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  show: oni-academic-defaults
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in ("",none,[])
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  let units=people.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let note-only=m("citation_form")=="notes"
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:25mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,fill:black)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let note-label(n)=label("opentimes-note-"+str(n))
  set footnote(numbering:"1")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-label(n),str(n)))
  }
  let targets=slots.at("bib_entries",default:()).filter(e=>e.at("target",default:none)!=none).map(e=>label(e.target))
  show link:l=>if note-only and l.dest in targets{l.body}else{l}
  let front(c,size:12pt,font:zh-serif,weight:"regular",where:left,sticky:false,above:6pt,below:6pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
      align(where,c)
    })
  }
  let title-note=named and (has(m("funding")) or has(s("acknowledgements")))
  front([#meta.title#if title-note{super("*")}],size:18pt,font:zh-strong,weight:"bold",where:center,above:10pt,below:10pt,sticky:true)
  if people.len()>0{front(people.map(a=>a.name).join("　"),where:center,sticky:true)}
  if has(s("abstract")){front([#strong[【内容提要】]#s("abstract")])}
  if meta.keywords_list.len()>0{front([#strong[【关键词】]#meta.keywords_list.join("　")])}
  if has(m("title_en")){front(m("title_en"),font:latin-serif,size:14pt,weight:"bold",where:center,sticky:true)}
  if has(s("abstract-en")){front([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{front([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  set heading(numbering:(..args)=>{
    let ns=args.pos()
    let n=ns.last()
    if ns.len()==1{numbering("一、",n)}
    else if ns.len()==2{numbering("（一）",n)}
    else if ns.len()==3{numbering("1.",n)}
    else{numbering("（1）",n)}
  },supplement:[节])
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):it=>pad(left:2em,it)
  show heading.where(level:3):it=>pad(left:2em,it)
  show heading.where(level:4):it=>pad(left:2em,it)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,justify:false)
  show figure.caption:set align(center)
  show figure.caption.where(position:top):set block(sticky:true)
  show figure:set block(above:6pt,below:6pt)
  set table(stroke:.5pt,align:left+top,inset:(x:4pt,y:3pt))
  show table.cell:set text(font:zh-serif,size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  if has(s("body")){s("body")}
  if has(s("appendix")){{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if title-note{
    front([
      #super("*")#if has(m("funding")){m("funding")}
      #if has(s("acknowledgements")){s("acknowledgements")}
    ],size:10.5pt)
  }
  let manual=s("bib_manual")
  let refs=slots.at("bib_entries",default:())
  if not note-only and (refs.len()>0 or has(manual)){
    front([参考文献：],font:zh-strong,weight:"bold",sticky:true,above:10pt,below:6pt)
    set par(justify:false)
    if has(manual){manual}
    if slots.at("bib_entries",default:()).any(e=>e.label!=none){
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:1em)
    }else{
      let ordered=(refs.filter(e=>e.lang=="zh").sorted(key:e=>e.order)
        + refs.filter(e=>e.lang=="ja").sorted(key:e=>e.order)
        + refs.filter(e=>e.lang=="en").sorted(key:e=>e.order)
        + refs.filter(e=>e.lang not in ("zh","ja","en")).sorted(key:e=>e.order))
      if ordered.len()>0{
        set text(size:10.5pt)
        oni-bib-default(mode:"hanging",entries:ordered,leading:4.5pt,entry-spacing:4.5pt,hanging-indent:1em)
      }
    }
  }
  context {
    let notes=query(footnote)
    if notes.len()>0 or has(s("notes")){
      front([【注释】],font:zh-strong,weight:"bold",sticky:true,above:10pt,below:6pt)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4.5pt,spacing:4.5pt,justify:false)
          [#n#note-label(n) #f.body]
        })
      }
      if has(s("notes")){front(s("notes"),size:10.5pt)}
    }
  }
  if named{
    if units.len()>0{front([#strong[作者单位：]#units.join("；")],size:10.5pt)}
    if has(m("author_info")){front([#strong[作者信息：]#m("author_info")],size:10.5pt)}
    if has(m("contact")){front([#strong[联系方式：]#m("contact")],size:10.5pt)}
    let emails=people.map(a=>a.at("email",default:"")).filter(has).dedup()
    if emails.len()>0{front([#strong[电子邮箱：]#emails.join("；")],size:10.5pt)}
    if has(m("ai_disclosure")){front([#strong[生成式人工智能工具使用说明：]#m("ai_disclosure")],size:10.5pt)}
  }
}
