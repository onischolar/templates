#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let m(k,default:"")={let v=meta.at(k,default:default);if v==none{default}else{v}}
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],[ ],"")
  let blind=m("is_blind",default:false)==true
  let by=if blind{()}else{m("authors",default:()).map(a=>a.at("name",default:"")).filter(has)}
  let who=if by.len()>0{by.join("、")}else{""}
  let tx(x,z:12pt,f:zh-serif,b:false)=text(x,font:f,size:z,weight:if b{"bold"}else{"regular"})
  let mid(x)=align(center,x)
  let plain(x)={set par(first-line-indent:0pt,justify:false);x}
  let margin=(top:72pt,bottom:72pt,left:90pt,right:90pt)
  let cover-pair(l,v)=grid(columns:(78.5pt,1fr),align:left+top,
    text(tx(l,z:13pt,f:zh-sans,b:true),tracking:1.2pt),
    block(width:100%,inset:(bottom:2pt),stroke:(bottom:.55pt),tx(v,z:13pt,b:true)))
  set document(title:m("title"),author:by)
  set page(paper:"a4",margin:margin)
  if not blind{
    page(paper:"a4",margin:(..margin,top:81.5pt,bottom:48pt),header:none,footer:none)[
      #set par(first-line-indent:0pt,justify:false,leading:7pt,spacing:7pt)
      #align(right,tx([硕士研究生课程论文],z:15pt,b:true))
      #v(96pt)
      #align(left,image("school-wordmark.png",alt:"四川外国语大学校徽及校名",width:394.5pt))
      #v(1fr)
      #mid(tx(m("title"),z:25pt,f:zh-kai,b:true))
      #if has(m("subtitle")){v(12pt);mid(tx(m("subtitle"),z:16pt,f:zh-kai,b:true))}
      #v(1fr)
      #pad(left:73pt,right:62pt)[
        #for (l,vv) in (([课程名称：],m("course")),([任课教师：],m("instructor")),([姓　　名：],who),([学　　号：],m("student_id")),([年　　级：],m("cohort")),([专业名称：],m("major")),([研究方向：],m("research_area"))){
          cover-pair(l,vv)
          v(19pt)
        }
      ]
      #v(15pt)
      #mid(tx([四川外国语大学研究生院制],z:11.5pt,b:true))
    ]
  }
  set text(font:zh-serif+latin-serif,size:12pt,lang:"zh",top-edge:.88em,bottom-edge:-.12em)
  set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true),justify:true)
  show raw.where(block:true):oni-raw-block
  mid(plain(tx(m("title"),z:16pt,f:zh-sans,b:true)))
  if has(m("subtitle")){mid(plain(tx(m("subtitle"),z:14pt)))}
  if has(m("title_en")){mid(plain(tx(m("title_en"),z:13pt,f:latin-serif,b:true)))}
  let para(k,l,kw,prefix)={
    if has(s(k)){
      v(8pt)
      [#tx(l,f:if k=="abstract"{zh-sans}else{latin-serif},b:true)#s(k)]
      if has(m(kw)){plain([#tx(prefix,b:true)#m(kw)])}
    }
  }
  para("abstract",[摘要：],"keywords",[关键词：])
  para("abstract-en",[Abstract: ],"keywords_en",[Keywords: ])
  set heading(numbering:"1.1")
  show heading:it=>{
    let n=if it.numbering==none{[]}else{context numbering(it.numbering,..counter(heading).at(it.location()))+h(.7em)}
    block(width:100%,sticky:true,above:8pt,below:8pt,plain(tx([#n#it.body],z:if it.level==1{14pt}else{12pt},f:zh-sans,b:true)))
  }
  show figure:set align(center)
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  s("body")
  if not blind and has(s("acknowledgements")){heading(numbering:none,[致谢]);s("acknowledgements")}
  if has(s("bibliography")){heading(numbering:none,[参考文献]);plain(render-bib(s("bibliography"),size:12pt))}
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
  if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none,[附录])})}
}
