#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:)) = {
  show:oni-academic-defaults
  // Put the lower rule on the header row so it repeats with the header.
  let named=not meta.is_blind
  let names=if named { meta.authors.map(a=>a.name) } else { () }
  let g(k)=meta.at(k,default:"")
  let p(k)=if named { g(k) } else { "" }
  let face=zh-serif+latin-serif
  let boxpart(t,c,first:false)=block(width:100%,stroke:.5pt,breakable:true,{
    let label(chars,x) = place(left+top,dx:x,dy:12pt,
      block(width:18pt,align(center,stack(spacing:5pt,..chars.map(ch=>text(size:10pt,ch))))))
    if first { label(("开","题","报","告"),3pt) }
    label(t.clusters(),23pt)
    pad(left:42pt,block(width:100%,stroke:(left:.5pt),inset:(left:8pt,right:8pt,y:9pt),breakable:true,{
      c
      v(if first { 57pt } else { 67pt })
    }))
  })
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:(x:27mm,top:26mm,bottom:29mm),numbering:none)
  set text(font:face,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:4pt,spacing:4pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:9pt,below:5pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.caption:set text(size:10.5pt)
  align(center,text(size:14pt,[洛阳师范学院本科毕业论文（设计）开题报告]))
  v(6pt)
  table(columns:(9mm,29mm,14mm,1fr,1.15fr,1fr),align:center+horizon,inset:4.5pt,stroke:.5pt,
    table.cell(rowspan:4,[]),[姓　名],[性别],[学　号],[专　业],[年　级],
    names.join("、"),[#p("student_gender")],[#p("student_code")],[#p("major")],[#p("grade")],
    table.cell(rowspan:2,[题目]),table.cell(rowspan:2,colspan:3,meta.title),[课题来源],
    [#g("project_origin")])
  boxpart("综述",{
    text(size:9pt,[说明选题目的、意义，国内外研究现状等])
    v(4pt)
    set heading(numbering:"1.1")
    slots.body
    if slots.bibliography != none { render-bib(slots.bibliography) }
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
    if "appendix" in slots {render-appendix(slots.appendix)}
  },first:true)
  let sign()=block(width:100%,stroke:.5pt,inset:6pt,breakable:false,
    grid(columns:(1fr,1fr),align:(left,right),[指导教师签名：],[年　　月　　日]))
  if "proposal-method" in slots {
    boxpart("思路及方法",slots.at("proposal-method"))
    if named { sign() }
  } else if named {
    block(width:100%,breakable:false,{
      boxpart("思路及方法",[])
      sign()
    })
  }
  block(above:9pt,text(size:9pt,[课题来源：（1）教师拟定；（2）学生自选；（3）企业和社会征集；（4）科研单位提供。]))
}
