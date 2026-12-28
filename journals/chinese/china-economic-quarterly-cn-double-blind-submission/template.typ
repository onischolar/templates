#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let blind=meta.is_blind
  let authors=if blind{()}else{meta.authors}
  let m(k,fallback:"")=meta.at(k,default:fallback)
  let s(k)=slots.at(k,default:[])
  let face=zh-fangsong
  let fs=10.5pt
  let pitch=15.6pt
  let dim=(paper:"a4",margin:25mm)
  let lineblock(x,n:10.5pt,font:face,weight:"regular",edge:left,indent:0pt,p:15.6pt)=if x not in ([],none,""){
    block(width:100%,{
      set text(font:font,size:n,weight:weight,top-edge:1em,bottom-edge:0pt)
      set par(leading:p - n,spacing:p - n,first-line-indent:(amount:indent,all:true),justify:edge==left)
      align(edge,x)
    })
  }
  let kv(tag,value)=if value not in ("",none){lineblock([#tag #value])}
  let rows(k,index)=m(k).split("\n").map(x=>x.split("｜")).find(r=>r.len()==2 and r.first()==str(index))
  show:oni-academic-defaults
  set document(title:meta.title,author:())
  let on-title(title)=lineblock(title,n:18pt,p:24pt,font:zh-serif,weight:"bold",edge:center)
  let author-cover()={
    on-title(meta.title)
    v(13pt)
    for (idx,a) in authors.enumerate(){
      let i=idx+1
      let bands=a.at("affiliation_list",default:()).map(u=>u.name).filter(u=>u!="").dedup().join("；")
      let en-list=a.at("affiliation_list",default:()).map(u=>u.at("name_en",default:"")).filter(u=>u!="")
      let en-bands=if en-list.len()>0{en-list.join("; ")}else{a.at("affiliation_en",default:"")}
      let phone=rows("author_phones",i)
      let email=rows("author_emails",i)
      lineblock([#i. #a.name #h(1em)#a.at("name_en",default:"")],font:zh-serif,weight:"bold")
      kv([工作单位：],bands)
      kv([Affiliation: ],en-bands)
      kv([电话：],if phone!=none{phone.last()}else{a.at("phone",default:"")})
      kv([电子邮件：],if email!=none{email.last()}else{a.at("email",default:"")})
      v(6pt)
    }
    kv([通信作者地址：],m("contact_address"))
    if s("acknowledgements")!=[]{lineblock([致谢：#s("acknowledgements")])}
  }
  if not blind and m("cover_only")=="yes"{return page(..dim,numbering:none,header:none,footer:none,author-cover())}
  if authors.len()>0{page(..dim,numbering:none,header:none,footer:none,author-cover())}
  let ai=m("ai_disclosure_pdf")
  if ai!=""{oni-embed-pdf-pages(ai,pages:range(1,int(m("ai_disclosure_count",fallback:"1"))+1))}
  set page(..dim,numbering:"1",number-align:center,header:none,footer-descent:6mm)
  counter(page).update(1)
  set text(font:face,size:fs,top-edge:1em,bottom-edge:0pt,lang:"zh")
  set par(first-line-indent:(amount:2em,all:true),leading:pitch - fs,spacing:pitch - fs,justify:true)
  on-title(meta.title)
  if s("abstract")!=[]{lineblock([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{lineblock([#strong[关键词：]#meta.keywords_list.join("；")])}
  if m("title_en")!=""{lineblock(m("title_en"),n:14pt,p:21pt,font:latin-serif,weight:"bold",edge:center)}
  if s("abstract-en")!=[]{lineblock([#strong[Abstract:] #s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{lineblock([#strong[Keywords:] #meta.keywords_en_list.join("; ")],font:latin-serif)}
  kv([JEL 分类号：],m("jel"))
  let seq=slots.body.at("children",default:(slots.body,))
  let num(..args)={
    let p=args.pos()
    numbering(("一、","（一）","1.","（1）").at(p.len()-1,default:"①"),p.last())
  }
  set heading(numbering:num)
  show heading:t=>context{
    let n=if t.numbering==none{[]}else{numbering(t.numbering,..counter(heading).at(t.location()))}
    let d=t.depth
    block(sticky:true,above:if d==1{15.6pt}else if d==2{15.6pt}else{0pt},below:if d==1{12.1pt}else{0pt},
      lineblock([#n #t.body],n:if d==1{14pt}else{fs},font:if d==1{zh-kai}else{face},p:if d==1{19.1pt}else{pitch},edge:if d==1{center}else{left},indent:if d==1{0pt}else{2em}))
  }
  let bodyflow()={
    let i=0
    while i < seq.len(){
      let h0=seq.at(i)
      if h0.func()==heading and h0.depth>=4{
        let j=i+1
        while j < seq.len() and seq.at(j).func() in (parbreak,[ ].func(),metadata){j+=1}
        let t=seq.at(j,default:none)
        if t==none or t.func() in (heading,figure,list,enum,block,math.equation){h0;i+=1}
        else{
          let k=j
          while k < seq.len() and not (seq.at(k).func() in (parbreak,heading,figure,list,enum,block,math.equation)){k+=1}
          box(width:0pt,height:0pt,hide(h0))
          for a in seq.slice(i+1,j).filter(z=>z.func()==metadata){a}
          context [#numbering(num,..counter(heading).get())#h0.body#h(1em)#seq.slice(j,k).join()]
          i=k
        }
      }else{h0;i+=1}
    }
  }
  set footnote(numbering:"1")
  show footnote.entry:set text(font:face,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  show math.equation.where(block:true):set math.equation(numbering:"(1)",number-align:right)
  show regex("[!-~]{48,}"):t=>t.text.clusters().chunks(13).map(x=>x.join("")).join(sym.zws)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure(gap:5pt)
  show figure.caption:set align(center)
  show figure.caption:set text(font:face,size:fs)
  show figure.caption:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  set table(stroke:none,inset:(x:2.2pt,y:2.4pt),align:center)
  show table:set text(font:face,size:fs)
  show table:set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  show table:t=>{
    let q=t.children.at(0,default:none)
    if q!=none and q.func()==table.header and not t.children.any(x=>x.func()==table.hline){
      table(columns:t.columns,align:t.align,table.header(table.hline(stroke:.8pt),..q.children,table.hline(stroke:.45pt)),
        ..t.children.slice(1),table.hline(stroke:.8pt))
    }else{t}
  }
  bodyflow()
  if slots.bib_entries.len()>0{
    block(sticky:true,lineblock([参考文献],font:zh-kai,n:14pt,p:20pt,edge:center))
    {set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt);slots.at("bib_manual",default:none)}
    let es=slots.bib_entries.enumerate().map(((i,e))=>{e.insert("label",[[#(i+1)]]);e})
    oni-bib-default(entries:es,leading:5.1pt,entry-spacing:5.1pt)
  }else if slots.at("bibliography",default:none) not in (none,[]){block(sticky:true,lineblock([参考文献],font:zh-kai,n:14pt,p:20pt,edge:center));set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt);slots.bibliography}
  if s("appendix")!=[]{{
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[在线附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[在线附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        show math.equation.where(block:true):set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[在线附录 A]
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
}
