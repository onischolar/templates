#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let g(k)=meta.at(k,default:"")
  let names=if meta.is_blind{()}else{meta.authors.map(a=>a.name)}
  let pg=(paper:"a4",margin:(top:28mm,bottom:16mm,left:34mm,right:20mm))
  let basefont=(..zh-serif,..latin-serif)
  set document(title:meta.title,author:names)
  set text(font:basefont,lang:"zh",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:11.4pt,spacing:11.4pt)
  set heading(numbering:(..a)=>numbering("1.1",..a.pos()))
  show heading: it=>block(above:if it.level==1{18pt}else{6pt},below:6pt,sticky:true,text(it,font:basefont,size:if it.level==1{14pt}else{12pt},weight:"bold"))
  show figure.where(kind:image): set figure(supplement:[图],numbering: n=>numbering("1.1",counter(heading).get().first(default:1),n))
  show figure.where(kind:table): set figure(supplement:[表],numbering: n=>numbering("1.1",counter(heading).get().first(default:1),n))
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:basefont,size:10.5pt)
  show figure.caption: set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  show table: set text(font:basefont,size:10.5pt)
  show math.equation.where(block:true): set math.equation(numbering:n=>numbering("(1.1)",counter(heading).get().first(default:1),n))
  show heading.where(level:1): it=>{
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
    it
  }
  if not meta.is_blind {
    page(paper:"a4",margin:(x:25.4mm,top:20mm,bottom:15mm),header:none,footer:none,numbering:none,{
      set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
      pad(left:27.3pt,image("wordmark.png",alt:"上海工程技术大学校名",width:156pt))
      v(144pt)
      align(center,text([本科生毕业设计（论文）开题报告],font:zh-sans,size:26pt))
      v(199pt)
      let labels=([题　　目],[学　　院],[专　　业],[学　　号],[姓　　名],[指导教师],[完成日期])
      let vals=(meta.title,g("college"),g("major"),g("student_id"),names.join("、"),g("advisor"),g("completion_date"))
      align(center,text(size:14pt,grid(columns:(74pt,240pt),column-gutter:6pt,row-gutter:0pt,align:(left+top,left+top),
        ..labels.zip(vals).enumerate().map(((i,(k,x)))=>(
         block(height:if i==0{79pt}else{39.6pt},k),
         if i==0{
           block(height:69pt,{block(width:100%,height:31pt,stroke:(bottom:.5pt),x);v(0pt);block(width:100%,height:31pt,stroke:(bottom:.5pt),[])})
         }else{block(width:100%,height:23pt,stroke:(bottom:.5pt),x)}
       )).flatten())))
    })
  }
  set page(..pg,header-ascent:4mm,footer-descent:15pt,header:context {
    let title=if g("short_title")==""{meta.title}else{g("short_title")}
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:1.5pt),grid(columns:(230pt,1fr),align:(left+bottom,right+bottom),
      text([上海工程技术大学毕业设计（论文）],size:14pt),
      text(title,size:9pt)))
  },footer:context align(center,text(font:latin-serif,size:9pt,counter(page).display("1"))))
  counter(page).update(1)
  v(22pt);align(center,text(meta.title,font:zh-sans,size:16pt,weight:"bold"));v(18pt)
  slots.body
  if slots.bibliography not in (none,[]){
    heading(level:1,numbering:none)[参考文献]
    render-bib(slots.bibliography)
  }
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
      show math.equation.where(block:true):set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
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
  if "appendix" in slots {render-appendix(slots.appendix, bare:{heading(level:1,numbering:none)[附录]})}
}
